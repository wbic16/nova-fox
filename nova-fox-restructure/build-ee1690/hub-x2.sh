#!/bin/bash
grep -o "whistleGainAt,.\{0,30\}" ~/nf-build-ee1690/builds/demo159/test3.mjs | head -3
grep -c "WHISTLE_GAIN, whistleNoteHz, whistleGainAt," ~/nf-build-ee1690/builds/demo159/test3.mjs || true
