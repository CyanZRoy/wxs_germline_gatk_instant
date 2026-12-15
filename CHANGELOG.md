# Changelog

## 2026-12-15

- Moved VCF filtering before ANNOVAR for WES and WGS. The unannotated `*_hc.filtered.vcf` now supplies ANNOVAR with only `FILTER=PASS` calls on chr1–chr22, chrX, chrY and chrM. A BED also produces `*_hc.target.filtered.vcf`. Annotation filenames now start with `*_hc.filtered.`.
- Filter BED targets once in `bed_to_interval_list` using the sequence dictionary and FASTA index. Log counts and missing contigs, reject empty results, and use the retained BED for Picard, Qualimap, BQSR, model selection, and VCF filtering.
- Skip target preparation and target VCF filtering without a BED. Made the hybrid selection metrics output optional because WGS runs skip CollectHsMetrics.

## 2026-12-14

- Enabled `DROP_MISSING_CONTIGS=true` in Picard BedToIntervalList to skip BED intervals on contigs absent from the supplied dictionary. Other tasks still use the original BED.

## 2026-12-02

- Added the shared, configurable 24 GiB maximum Java heap for Dedup, Qualimap, deduplicated BAM metrics, Realigner, and BQSR on the default 32 GiB instance. Qualimap previously allowed up to 60 GiB. Dedup now prints the effective maximum heap at JVM startup.

## 2026-11-18

- Excluded DeepVariant `RefCall` records from both VCF outputs of `filter_vcf` by matching the `FILTER` column.
- Changed ANNOVAR to read its annotation database from the supplied path instead of copying the entire directory into `/tmp`; VCF input and annotation outputs still use server-local work space.
- Audited the other tasks and removed repeated FASTA/index copies from mapping, Realigner, BQSR, metrics, and Haplotyper; removed the unused FASTA copy from BedToIntervalList.
- Changed FastQ Screen to read its reference directory at the supplied path while rewriting the config's old hard-coded reference prefix into a local config file. BQSR still stages its two named known-sites VCFs and sidecars.

## 2026-11-16

- Moved compute-heavy task input, intermediate, and output I/O to unique server-local `/tmp` work directories, copying declared results back to the WDL call directory.
- Preserved readable `script.txt`, `stdout.txt`, and `stderr.txt` copies in every task call directory.
- Corrected the `filter_vcf` output declaration from `.vcff` to the `.vcf` file produced by the command.
