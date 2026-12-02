# Project knowledge

- `workflow.wdl` imports the task definitions in `tasks/`. Keep task input and output names stable when changing execution internals.
- The Choppy/Cromwell call directory may be on mounted storage. Task commands stage sample inputs into a unique `/tmp` directory on the compute node, perform intermediate I/O there, and copy declared outputs back to the original `$PWD` before exit.
- Read-only reference directories (FASTA with indexes, FastQ Screen indexes, and ANNOVAR databases) stay at their supplied paths. Avoid copying entire reference directories into each task's `/tmp` directory. BQSR stages only the two named known-sites VCFs and their sidecars, matching the somatic pipeline's pattern.
- Task commands copy `script`, `stdout`, and `stderr` in the call directory to `.txt` counterparts on exit for convenient inspection. Keep this behavior when editing tasks.
- Reference resources are passed as WDL `File` directory inputs. Tools can find FASTA indexes and sequence dictionaries beside the original FASTA, and variant indexes beside the named VCFs.
- `MEDcluster_config` defaults to 16 vCPUs and 32 GiB of RAM (`ecs.c7a.4xlarge`). Dedup, Qualimap, deduplicated BAM metrics, Realigner, and BQSR share the `med_java_heap_gib` default of 24 GiB per JVM. Adjust the heap budget if the instance or effective container memory limit changes. Leave headroom for native memory and other processes.
- For a Dedup `Java heap space` failure, check the JVM `Max. Heap Size` and Picard `maxMemory` in the task log. `Runtime.totalMemory()` reports the currently committed heap, and `-Xms` controls the initial heap size.
