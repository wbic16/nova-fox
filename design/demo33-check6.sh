#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
grep -n 'TUNNEL_BLOCKS\|export const TUNNEL\|export function makeTunnel\|export function tunnel' $A/world.js | head -20
