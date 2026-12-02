# Changelog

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
