# TODO

- On Choppy, check that `*_hc.filtered.vcf` contains only PASS records and compare chrY and chrM PASS counts with the raw WES and WGS calls. Check ANNOVAR output for these contigs and for a header-only input.
- On Choppy, rerun a sample whose BED includes `chr22_KI270879v1_alt`. Check the excluded interval counts in `call-bed_to_interval_list/stderr.txt`, the retained BED, and completion of both BQSR commands. Verify a no-BED run skips hybrid selection metrics.
- Run a small sample end to end on the target Choppy server to verify local disk capacity, reference sidecar availability, FastQ Screen configuration paths, and task log retention.
- Rerun the BAM that failed in MarkDuplicates on the default MED instance. Confirm a 24 GiB maximum heap in the task log and record peak task memory against the effective container limit.
- Measure reference access time on the target storage before considering any shared local reference cache; per-task full-directory copies are intentionally avoided.
