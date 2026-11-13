#!/bin/bash
# check_gom4_inputs.sh -- compare the GoM4 Jul inputs with the GoM3 Jul inputs BEFORE submitting.
#
# Usage: bash check_gom4_inputs.sh <GoM3 inner folder> <GoM4 inner folder>
#   Locally (Git Bash, from the repo's experiments/ folder) once both input sets are generated, or on
#   poseidon from /vortexfs1/share/jilab/cthompson/BOF_PT/PT_output, where each experiment's
#   namelists sit next to its outputs (local inputs are deleted after upload):
#   bash ../../hpc/check_gom4_inputs.sh \
#        GMB_superD_Forward_Jul/GMB_superD_Forward_Jul \
#        GMB_gom4_superD_Forward_Jul/GMB_gom4_superD_Forward_Jul
# Written for GMB_gom4_superD_Forward_Jul: the "expect" counts and the two dates it opens
# (2016-07-01, 2022-09-30) are that run's. Edit them for another GoM3/GoM4 pair.
#
# What "identical apart from the FVCOM forcing" means, checked four ways:
#   1. counts: 644 namelists and 644 ini files (7 yr x 92 releases)
#   2. 2016 exists in both: each GoM4 2016 namelist, with gom4 -> gom3, must be byte-identical
#      to the GoM3 namelist for the same date. The full diff for Jul 1 is printed.
#   3. all years: with the date lines (beg/end/mjd_offset) and the forcing line removed, every
#      GoM4 namelist must be the same text as the GoM3 2016 ones (one md5 across 644 + 92).
#   4. every GoM4 ini file (seed positions + depths) must equal the GoM3 one.
#   Plus per-namelist sanity: end - beg = 60, forcing = gom4_<year>06..12, beg = day of year.

G3="${1:?usage: check_gom4_inputs.sh <GoM3 inner folder> <GoM4 inner folder>}"
G4="${2:?usage: check_gom4_inputs.sh <GoM3 inner folder> <GoM4 inner folder>}"

echo "=== 1. counts (GoM4 expect 644 / 644; GoM3 2760)"
echo "GoM3 namelists: $(find "$G3" -name standard_sta_fit.nml | wc -l)"
echo "GoM4 namelists: $(find "$G4" -name standard_sta_fit.nml | wc -l)    ini: $(find "$G4" -name test_ini.txt | wc -l)"
echo "GoM4 releases per year:"
for d in "$G4"/no_bio_depth_keeping*; do
    echo "  $(basename "$d"): $(find "$d" -name standard_sta_fit.nml | wc -l)"
done

echo
echo "=== 2a. full diff, 2016-07-01, GoM3 (<) vs GoM4 (>): expect ONLY the forcing_file line"
diff "$G3/no_bio_depth_keeping2016/standardsta_fit_20160701/standard_sta_fit.nml" \
     "$G4/no_bio_depth_keeping2016/standardsta_fit_20160701/standard_sta_fit.nml"

echo
echo "=== 2b. all 92 dates of 2016: GoM4 namelist with gom4->gom3 vs GoM3 namelist"
n_same=0; n_diff=0
for f4 in "$G4"/no_bio_depth_keeping2016/standardsta_fit_*/standard_sta_fit.nml; do
    rel=$(basename "$(dirname "$f4")")
    f3="$G3/no_bio_depth_keeping2016/$rel/standard_sta_fit.nml"
    if [ ! -f "$f3" ]; then echo "  NO GoM3 TWIN for $rel"; n_diff=$((n_diff+1)); continue; fi
    if sed 's/gom4/gom3/g' "$f4" | cmp -s - "$f3"; then
        n_same=$((n_same+1))
    else
        echo "  DIFFERS: $rel"; n_diff=$((n_diff+1))
    fi
done
echo "  identical after gom4->gom3: $n_same    differ: $n_diff    (expect 92 / 0)"

echo
echo "=== 3. all settings except date + forcing: number of distinct namelist bodies (expect 1)"
find "$G3/no_bio_depth_keeping2016" "$G4" -name standard_sta_fit.nml -print0 |
    xargs -0 -n 1 sh -c 'grep -v "beg_time_days\|end_time_days\|mjd_offset\|forcing_file" "$0" | md5sum' |
    sort | uniq -c

echo
echo "=== 4. initial positions: distinct test_ini.txt files across GoM3 + GoM4 (expect 1 line)"
find "$G3" "$G4" -name test_ini.txt -print0 | xargs -0 md5sum | awk '{print $1}' | sort | uniq -c
echo "particles in first ini: $(head -1 "$G4/no_bio_depth_keeping2016/standardsta_fit_20160701/test_ini.txt")  (expect 2509)"

echo
echo "=== 5. per-namelist sanity, GoM4 (prints problems only)"
n_bad=0
for f in $(find "$G4" -name standard_sta_fit.nml | sort); do
    rel=$(basename "$(dirname "$f")"); ymd=${rel: -8}; yr=${ymd:0:4}
    beg=$(grep beg_time_days "$f" | tr -dc '0-9.\n' | head -1)
    end=$(grep end_time_days "$f" | tr -dc '0-9.\n' | head -1)
    doy=$((10#$(date -d "$ymd" +%j)))
    horizon=$(awk -v b="$beg" -v e="$end" 'BEGIN{print e-b}')
    n_forc=$(grep -o "gom4_hourly/gom4_${yr}\(06\|07\|08\|09\|10\|11\|12\)\.nc" "$f" | wc -l)
    n_gom3=$(grep -c gom3 "$f")
    if [ "$horizon" != "60" ] || [ "${beg%.*}" != "$doy" ] || [ "$n_forc" != "7" ] || [ "$n_gom3" != "0" ]; then
        echo "  PROBLEM $rel: beg=$beg doy=$doy horizon=$horizon gom4 files=$n_forc gom3 mentions=$n_gom3"
        n_bad=$((n_bad+1))
    fi
done
echo "  namelists with a problem: $n_bad (expect 0)"
grep -h "Dtop\|Dbot\|fix_dep\|dvmh_dn\|Tnind\|deltaT" "$G4/no_bio_depth_keeping2022/standardsta_fit_20220930/standard_sta_fit.nml"
