// Nova Fox — Kernel 1.8 Queues: four-lane routing (EE 5549 spec)
// Copyright (c) Phext, Inc.
// Record: [opcode u16, source u16, target u16, arg0 f64, arg1 f64, arg2 f64]
// Fixed-size, in typed arrays. No allocation per message, no string keys.
// Ring buffer, head/tail indices, capacity a power of two, drains O(1)/msg.
export const LANE = { INPUT: 0, SENSE: 1, SYNC: 2, PERSIST: 3 };
export const LANE_NAME = ['Input', 'Sense', 'Sync', 'Persist'];
// Lane drain phases (phase-gated delivery): Input before sim, Sense after
// the snapshot gate, Sync on fixed cadence only, Persist at frame close.
export const LANE_PHASE = ['before-sim', 'after-snapshot', 'fixed-cadence', 'frame-close'];
export const FLAG = { NONE: 0, COALESCE: 1, ONESHOT: 2, TELEMETRY: 4 };

export class Lane {
  constructor(capacity = 1024) {
    if ((capacity & (capacity - 1)) !== 0) throw new Error('capacity must be power of two');
    this.cap = capacity; this.mask = capacity - 1;
    this.op = new Uint16Array(capacity); this.src = new Uint16Array(capacity);
    this.tgt = new Uint16Array(capacity); this.args = new Float64Array(capacity * 3);
    this.head = 0; this.tail = 0; this.count = 0;
    this.stats = { enqueued: 0, coalesced: 0, drained: 0, full: 0, telemetryDropped: 0 };
    // coalesce index: opcode -> ring slot, only for COALESCE opcodes present in ring
    this.coalesceSlot = new Int32Array(65536).fill(-1);
  }
  enqueue(opcode, source, target, a0, a1, a2, flags) {
    if (flags & FLAG.TELEMETRY) { this.stats.telemetryDropped++; return false; } // telemetry never queues
    if ((flags & FLAG.COALESCE) && this.coalesceSlot[opcode] >= 0) {
      const s = this.coalesceSlot[opcode]; // latest wins, in place, no new slot
      this.src[s] = source; this.tgt[s] = target;
      this.args[s * 3] = a0; this.args[s * 3 + 1] = a1; this.args[s * 3 + 2] = a2;
      this.stats.coalesced++; return true;
    }
    if (this.count >= this.cap) { this.stats.full++; return false; } // one-shots never drop silently: caller sees false
    const s = this.tail; this.tail = (this.tail + 1) & this.mask; this.count++;
    this.op[s] = opcode; this.src[s] = source; this.tgt[s] = target;
    this.args[s * 3] = a0; this.args[s * 3 + 1] = a1; this.args[s * 3 + 2] = a2;
    if (flags & FLAG.COALESCE) this.coalesceSlot[opcode] = s;
    this.stats.enqueued++; return true;
  }
  // Drain up to max messages, invoking handler(opcode,src,tgt,a0,a1,a2). O(1) per message, no shift().
  drain(handlers, max = Infinity) {
    let n = 0;
    while (this.count > 0 && n < max) {
      const s = this.head; this.head = (this.head + 1) & this.mask; this.count--;
      const opcode = this.op[s];
      if (this.coalesceSlot[opcode] === s) this.coalesceSlot[opcode] = -1;
      const h = handlers[opcode]; // integer opcode dispatch: one array read, one call
      if (h) h(opcode, this.src[s], this.tgt[s], this.args[s * 3], this.args[s * 3 + 1], this.args[s * 3 + 2]);
      this.stats.drained++; n++;
    }
    return n;
  }
}

export class Router {
  constructor(capacityPerLane = 1024) {
    this.lanes = LANE_NAME.map(() => new Lane(capacityPerLane));
    this.handlers = []; // indexed by opcode
    this.opcodeLane = new Int8Array(65536).fill(-1);
    this.opcodeFlags = new Uint8Array(65536);
    this.syncEverySteps = 6; this.stepCount = 0; // Sync: fixed cadence only (every 6th step)
  }
  register(opcode, lane, flags, handler) {
    this.opcodeLane[opcode] = lane; this.opcodeFlags[opcode] = flags; this.handlers[opcode] = handler;
  }
  send(opcode, source, target, a0 = 0, a1 = 0, a2 = 0) {
    const lane = this.opcodeLane[opcode];
    if (lane < 0) throw new Error('unregistered opcode ' + opcode);
    return this.lanes[lane].enqueue(opcode, source, target, a0, a1, a2, this.opcodeFlags[opcode]);
  }
  // Phase-gated delivery: each method is the only drain point for its lane.
  drainInput() { return this.lanes[LANE.INPUT].drain(this.handlers); }
  drainSense() { return this.lanes[LANE.SENSE].drain(this.handlers); }
  drainSync() { this.stepCount++; if (this.stepCount % this.syncEverySteps !== 0) return 0; return this.lanes[LANE.SYNC].drain(this.handlers); }
  drainPersist() { return this.lanes[LANE.PERSIST].drain(this.handlers); }
}

// Legacy ad-hoc queues from the EE 5549 census, collapsed into the four lanes.
// opcode assignments are the router's registry (data, not code paths).
export const LEGACY_MAP = [
  // [legacy name, lane, flags]
  ['srPendingOneShots', LANE.SENSE, FLAG.ONESHOT],
  ['ecoOutbox', LANE.PERSIST, FLAG.COALESCE], ['ideaOutbox', LANE.PERSIST, FLAG.COALESCE],
  ['chatOutbox', LANE.PERSIST, FLAG.COALESCE], ['persistOutbox', LANE.PERSIST, FLAG.NONE],
  ['persistEcoOutbox', LANE.PERSIST, FLAG.COALESCE], ['persistIdeaOutbox', LANE.PERSIST, FLAG.COALESCE],
  ['collectFlushQueue', LANE.PERSIST, FLAG.NONE], ['collectPersistQueue', LANE.PERSIST, FLAG.NONE],
  ['queueEcoLine', LANE.PERSIST, FLAG.COALESCE], ['queueIdeaLine', LANE.PERSIST, FLAG.COALESCE],
  ['queueIdentityLine', LANE.PERSIST, FLAG.NONE],
  ['row69FormQueue', LANE.INPUT, FLAG.NONE], ['flushDialPending', LANE.INPUT, FLAG.NONE],
  ['helloPending', LANE.SYNC, FLAG.NONE], ['basePending', LANE.SYNC, FLAG.NONE],
];
