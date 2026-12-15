task bed_to_interval_list {

	File reference_bed_dict
    File? bed
    File ref_dir
	String fasta
	String interval_list_name
	String docker
	String cluster_config
	String disk_size


	command <<<
	       set -e
	       call_dir="$PWD"
	       copy_task_logs() {
	           cp -f "$call_dir/script" "$call_dir/script.txt" 2>/dev/null || true
	           cp -f "$call_dir/stdout" "$call_dir/stdout.txt" 2>/dev/null || true
	           cp -f "$call_dir/stderr" "$call_dir/stderr.txt" 2>/dev/null || true
	       }
	       trap copy_task_logs EXIT
	       local_work=$(mktemp -d /tmp/bedinterval.XXXXXX)
	       cp -f "${bed}" "$local_work/input.bed"
	       cd "$local_work"

	       # Both Picard's dictionary and the alignment FASTA must contain each target.
	       awk -F '\t' '
	           { sub(/\r$/, "") }
	           FILENAME == ARGV[1] {
	               if ($1 == "@SQ")
	                   for (i = 2; i <= NF; i++)
	                       if ($i ~ /^SN:./) dict[substr($i, 4)] = 1
	               next
	           }
	           FILENAME == ARGV[2] { if (NF >= 2) fai[$1] = 1; next }
	           /^[[:space:]]*($|#|track([[:space:]]|$)|browser([[:space:]]|$))/ { next }
	           NF < 3 || $1 == "" || $2 !~ /^[0-9]+$/ || $3 !~ /^[0-9]+$/ {
	               print "Invalid BED record at line " FNR
	               bad = 1
	               exit 1
	           }
	           {
	               total++
	               if (!($1 in dict) || !($1 in fai)) {
	                   dropped[$1]++
	                   next
	               }
	               print $0 > "filtered.bed"
	               kept++
	           }
	           END {
	               if (bad) exit 1
	               for (c in dropped) {
	                   printf "BED dropped %s: %d intervals (missing from%s%s)\n", c, dropped[c], \
	                       (c in dict ? "" : " dictionary"), (c in fai ? "" : " FASTA index")
	               }
	               printf "BED intervals: input=%d kept=%d dropped=%d\n", total, kept, total-kept
	               if (!kept) {
	                   print "No BED intervals remain. Check the BED, sequence dictionary and FASTA index."
	                   exit 1
	               }
	           }
	       ' "${reference_bed_dict}" "${ref_dir}/${fasta}.fai" input.bed >&2

	       java -jar /usr/picard/picard.jar BedToIntervalList \
	           I=filtered.bed \
	           O="${interval_list_name}.txt" \
	           SD="${reference_bed_dict}" \
	           DROP_MISSING_CONTIGS=true
	       cp -f "${interval_list_name}.txt" "$call_dir/"
	       cp -f filtered.bed "$call_dir/${interval_list_name}.filtered.bed"
	>>>

	runtime {
		docker:docker
		instanceTypes: [cluster_config]
		systemDisk: "cloud " + disk_size
	}

	output {
		File interval_list = "${interval_list_name}.txt"
		File filtered_bed = "${interval_list_name}.filtered.bed"
	}
}
