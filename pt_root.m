function root = pt_root()
%PT_ROOT  Root folder of the particle-tracking repo (the folder holding this file).
%   Every local path in the MATLAB scripts is built from it, e.g.
%   [pt_root() '/data/GMB_150_latlon.csv'], so the scripts work wherever the
%   repo lives (Windows or Mac). Forward slashes throughout, so the result is
%   safe inside sprintf formats. It is a function rather than a variable so a
%   'clear all' in a script cannot remove it.
%
%   The repo root must be on the MATLAB path: run addpath('<repo root>') once
%   and savepath, or run scripts with the repo root as the current folder.
%   (Replaced the hard-coded C:/Users/camer/Desktop/Particle_Tracking/PT_workflow,
%   2026-11-13.)
root = strrep(fileparts(mfilename('fullpath')), '\', '/');
end
