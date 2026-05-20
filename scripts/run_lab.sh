#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

mkdir -p outputs

cat <<'MSG'
This script is intended for Ubuntu 22.04, matching the lab handout.
It builds the programs, runs the safe sections automatically, and saves
their outputs under outputs/.

Sections that need interactive monitoring, root privileges, or may cause
swap/thrashing are left as opt-in commands at the end.
MSG

make clean
make all

free -m | tee outputs/section0_free.txt
getconf PAGESIZE | tee outputs/section0_pagesize.txt
awk '/MemTotal/ {print $2 / 4}' /proc/meminfo | tee outputs/section0_frames.txt

./bin/layout | tee outputs/section1_layout.txt
./bin/layout_pie | tee outputs/section1_layout_pie_run1.txt
./bin/layout_pie | tee outputs/section1_layout_pie_run2.txt

./bin/demand | tee outputs/section2_demand.txt
perf stat -e page-faults ./bin/demand 2>&1 | tee outputs/section2_perf.txt

echo "Run with sudo on Ubuntu for Section 3:" | tee outputs/section3_note.txt
echo "  sudo ./bin/pagemap" | tee -a outputs/section3_note.txt

./bin/cow | tee outputs/section4_cow.txt

ldd /bin/bash | tee outputs/section5_ldd_bash.txt
ls -lh ./bin/hello_dynamic ./bin/hello_static | tee outputs/section5_sizes.txt
LD_DEBUG=libs ./bin/hello_dynamic 2>&1 | head -30 | tee outputs/section5_ld_debug.txt
cat /proc/self/maps | grep libc | tee outputs/section5_libc_maps.txt

./bin/alloc_trace | tee outputs/section6_alloc_trace.txt
strace -e brk,mmap ./bin/alloc_trace 2>&1 | tail -20 | tee outputs/section6_strace.txt

./bin/fragment | tee outputs/section7_fragment.txt

grep -E 'Active|Inactive' /proc/meminfo | tee outputs/section9_meminfo_before.txt
./bin/working_set 512 64 5 | tee outputs/section9_workingset_64.txt
grep -E 'Active|Inactive' /proc/meminfo | tee outputs/section9_meminfo_mid.txt
./bin/working_set 512 512 5 | tee outputs/section9_workingset_512.txt
grep -E 'Active|Inactive' /proc/meminfo | tee outputs/section9_meminfo_after.txt

cat /proc/sys/vm/swappiness | tee outputs/section10_swappiness.txt

cat <<'MSG' | tee outputs/manual_steps.txt
Manual / privileged sections still to run on Ubuntu:

Section 3:
  sudo ./bin/pagemap

Section 8:
  vmstat 1
  ./bin/swap_pressure

Section 10:
  vmstat 1
  ./bin/thrash

Capture screenshots after each required run and paste the measured values
into the submission file.
MSG
