 task filter_vcf {
	File vcf
	File? bed
	String sample_id = basename(vcf,".vcf")
	String docker
	String cluster_config
	String disk_size
	
	command <<<
		set -e -o pipefail
		call_dir="$PWD"
		copy_task_logs() {
			cp -f "$call_dir/script" "$call_dir/script.txt" 2>/dev/null || true
			cp -f "$call_dir/stdout" "$call_dir/stdout.txt" 2>/dev/null || true
			cp -f "$call_dir/stderr" "$call_dir/stderr.txt" 2>/dev/null || true
		}
		trap copy_task_logs EXIT
		local_work=$(mktemp -d /tmp/filtervcf.XXXXXX)
		cp -f "${vcf}" "$local_work/input.vcf"
		if [ -n "${bed}" ]; then cp -f "${bed}" "$local_work/input.bed"; fi
		cd "$local_work"
		grep '^#' input.vcf > header
		# Match the entire chromosome name to exclude alternate and random contigs.
		awk -F '\t' '$1 ~ /^chr([1-9]|1[0-9]|2[0-2]|X|Y|M)$/ && $7 == "PASS"' input.vcf > body.filtered
		cat header body.filtered > ${sample_id}.filtered.vcf
		if [ -f input.bed ]; then
			/opt/ccdg/bedtools-2.27.1/bin/bedtools intersect -a ${sample_id}.filtered.vcf -b input.bed > body.bed.filtered
			cat header body.bed.filtered > ${sample_id}.target.filtered.vcf
			cp -f ${sample_id}.target.filtered.vcf "$call_dir/"
		fi
		cp -f ${sample_id}.filtered.vcf "$call_dir/"
	>>>

	runtime {
		docker:docker
		instanceTypes: [cluster_config]
		systemDisk: "cloud " + disk_size
	}
	output {
		File filtered_vcf = "${sample_id}.filtered.vcf"
		Array[File] filtered_bed = glob("${sample_id}.target.filtered.vcf")
	}
}
