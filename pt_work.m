function d = pt_work()
%PT_WORK  Local staging folder for generated FISCM inputs.
%   The ensemble scripts in matlab/setup write one folder of namelists and
%   initial-position files per release here, before they are tarred and copied
%   to poseidon (README, steps 2-3). Gitignored. Replaced the hard-coded
%   C:/Users/camer/Desktop/Particle_Tracking (2026-11-13).
d = [pt_root() '/work'];
end
