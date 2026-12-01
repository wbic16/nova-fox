#!/bin/bash
set -e
cd ~/nf-ee1522
git add builds/demo101
git commit -q -m "F-GAME-70: galaxies drift at singularity rates (EE 1531)

world.js: GALAXY_DRIFT_RAD_PER_SEC = 2pi/24s, galaxyDriftAngle,
galaxyViewAt (rigid Y-rotation of galaxyView; distance/zenith/size
preserved, realms stay distinct). game3.js render path sets
skyGalaxies/skyGalaxyGlows rotation.y from elapsed time — no
allocation, no re-projection. Suite 1868/0."
git rev-parse HEAD
