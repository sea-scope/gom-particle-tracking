# Third-party MATLAB code in `matlab/toolbox/`

The MATLAB scripts add this folder to the path: `addpath(genpath([pt_root() '/matlab/toolbox']))`. It holds copies of code by other authors, mostly from MATLAB File Exchange. All rights remain with them.

| Item | Licence file included | Notes |
|---|---|---|
| `geom2d-2019.09.26/` | yes | geometry functions (`isPointInPolygon`, ...) |
| `freezeColors_v23_cbfreeze/` | yes | |
| `geostd/` | yes | |
| `safe/` | yes | |
| `tricontour/` | yes | |
| `brewermap.m`, `brewermap_view.m` | no | ColorBrewer colormaps (File Exchange) |
| `cptcmap/` | no | colour palette tables |
| `pcatool/` | no | |
| `vivid.m` | no | |
| `density_xy.m` | no | |
| `errorbar_groups.m` | no | |
| `nangeomean.m` | no | |
| `sp_proj.m` | no | state-plane ↔ lon/lat (zone 1802); needs the Mapping Toolbox |

**To do before relying on this repo for redistribution:** for each item without a licence file, add its original licence from the File Exchange page, or remove it and give the download link here instead.
