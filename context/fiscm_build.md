# FISCM source (modified build)

This folder is meant to hold a copy of the modified FISCM source and a diff against the base version, so the build used for the CINAR runs can be rebuilt or reviewed without access to anyone's home directory.

Not yet filled in. To fill it, on poseidon:

```bash
cd /vortexfs1/home/cameron.thompson/fiscm_gom/trunk

# what changed relative to the base copy this build started from
diff -ru --exclude='*.o' --exclude='*.mod' --exclude='fiscm' \
    /vortexfs1/home/zzang/Project_Scallop/particle_tracking/fiscm_gom/trunk . > ~/fiscm_changes.diff

# the source itself, without build products
tar -czf ~/fiscm_src_modified.tgz --exclude='*.o' --exclude='*.mod' --exclude='fiscm' .
```

Then, from a MobaXterm local terminal:

```bash
scp cameron.thompson@poseidon.whoi.edu:~/fiscm_changes.diff cameron.thompson@poseidon.whoi.edu:~/fiscm_src_modified.tgz \
    /drives/c/Users/camer/Desktop/Particle_Tracking/PT_guide/fiscm_src/
```

and update the "FISCM and its modifications" section of `../README.md` from the diff.
