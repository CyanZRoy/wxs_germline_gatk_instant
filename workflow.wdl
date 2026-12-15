import "./tasks/mapping.wdl" as mapping
import "./tasks/Dedup.wdl" as Dedup
import "./tasks/qualimap.wdl" as qualimap
import "./tasks/deduped_Metrics.wdl" as deduped_Metrics
import "./tasks/Realigner.wdl" as Realigner
import "./tasks/BQSR.wdl" as BQSR
import "./tasks/Haplotyper.wdl" as Haplotyper
import "./tasks/fastqc.wdl" as fastqc
import "./tasks/fastp.wdl" as fastp
import "./tasks/fastqscreen.wdl" as fastqscreen
import "./tasks/filter_vcf.wdl" as filter_vcf
import "./tasks/bed_to_interval_list.wdl" as bed_to_interval_list
import "./tasks/ANNOVAR.wdl" as ANNOVAR

workflow {{ project_name }} {

	File fastq_1
	File fastq_2
	File? bed

	String REPLACE_SENTIEON_DOCKER
	String DEEPVARIANT_DOCKER
	String FASTQCdocker
	String FASTQSCREENdocker
	String QUALIMAPdocker
	String BEDTOOLSdocker
	String PICARDdocker
	String annovar_docker

	String fastp_docker
	String adapter_sequence
	String adapter_sequence_r2
	String fastp_cluster
	String umi_loc
	Int trim_front1 
	Int trim_tail1 
	Int max_len1 
	Int trim_front2 
	Int trim_tail2  
	Int max_len2 
	Int disable_adapter_trimming
	Int length_required
	Int umi_len
	Int UMI
	Int qualified_quality_phred
	Int length_required1
	Int disable_quality_filtering
	String fasta
	File ref_dir
	File dbmills_dir
	String db_mills
	File dbsnp_dir
	String dbsnp
	String pl
	File reference_bed_dict
	File annovar_database

	File screen_ref_dir
	File fastq_screen_conf

	String sample_id
	String hg
	String interval_padding

	String disk_size
	String BIGcluster_config
	String MEDcluster_config
	Int med_java_heap_gib = 24
	String SMALLcluster_config

	
	if (defined(bed) && bed != "") {
		call bed_to_interval_list.bed_to_interval_list as bed_to_interval_list {
			input:
			bed=bed,
			ref_dir=ref_dir,
			fasta=fasta,
			interval_list_name=sample_id,
			reference_bed_dict=reference_bed_dict,
			docker=PICARDdocker,
			cluster_config=SMALLcluster_config,
			disk_size=disk_size
		}
	}

	call fastp.fastp as fastp {
		input: 
		sample_id=sample_id, 
		read1 = fastq_1, 
		read2 = fastq_2,
		docker = fastp_docker,
		cluster = fastp_cluster,
		disk_size = disk_size,
		adapter_sequence = adapter_sequence,
		adapter_sequence_r2 = adapter_sequence_r2,
		umi_loc = umi_loc,
		trim_front1 = trim_front1,
		trim_tail1 = trim_tail1, 
		max_len1  = max_len1,
		trim_front2  = trim_front2,
		trim_tail2   = trim_tail2,
		max_len2  = max_len2,
		disable_adapter_trimming = disable_adapter_trimming,
		length_required = length_required,
		umi_len = umi_len,
		UMI = UMI,
		qualified_quality_phred = qualified_quality_phred,
		length_required1 = length_required1,
		disable_quality_filtering = disable_quality_filtering
		}

	call mapping.mapping as mapping {
		input: 
		pl=pl,
		fasta=fasta,
		ref_dir=ref_dir,
		fastq_1=fastp.Trim_R1,
		fastq_2=fastp.Trim_R2,
		sample_id=sample_id,
		docker=REPLACE_SENTIEON_DOCKER,
		disk_size=disk_size,
		cluster_config=BIGcluster_config
	}

	call fastqc.fastqc as fastqc {
		input:
		read1=fastp.Trim_R1,
		read2=fastp.Trim_R2,
		sample_id=sample_id,
		docker=FASTQCdocker,
		cluster_config=MEDcluster_config,
		disk_size=disk_size
	}

	call fastqscreen.fastq_screen as fastqscreen {
		input:
		read1=fastp.Trim_R1,
		read2=fastp.Trim_R2,
		sample_id=sample_id,
		screen_ref_dir=screen_ref_dir,
		fastq_screen_conf=fastq_screen_conf,
		docker=FASTQSCREENdocker,
		cluster_config=MEDcluster_config,
		disk_size=disk_size
	}

	call Dedup.Dedup as Dedup {
		input:
		sorted_bam=mapping.sorted_bam,
		sorted_bam_index=mapping.sorted_bam_index,
		docker=REPLACE_SENTIEON_DOCKER,
		disk_size=disk_size,
		cluster_config=MEDcluster_config,
		java_heap_gib=med_java_heap_gib
	}

	call qualimap.qualimap as qualimap {
		input:
		bam=Dedup.Dedup_bam,
		bai=Dedup.Dedup_bam_index,
		bed=bed_to_interval_list.filtered_bed,
		docker=QUALIMAPdocker,
		disk_size=disk_size,
		cluster_config=MEDcluster_config,
		java_heap_gib=med_java_heap_gib
	}		

	call deduped_Metrics.deduped_Metrics as deduped_Metrics {
		input:
		fasta=fasta,
		ref_dir=ref_dir,
		bed=bed_to_interval_list.filtered_bed,
		Dedup_bam=Dedup.Dedup_bam,
		Dedup_bam_index=Dedup.Dedup_bam_index,
		docker=REPLACE_SENTIEON_DOCKER,
		interval_list=bed_to_interval_list.interval_list,
		disk_size=disk_size,
		cluster_config=MEDcluster_config,
		java_heap_gib=med_java_heap_gib
	}

	## Bam realignment doesn't support in GATK 4
	call Realigner.Realigner as Realigner {
		input:
		fasta=fasta,
		ref_dir=ref_dir,
		Dedup_bam=Dedup.Dedup_bam,
		Dedup_bam_index=Dedup.Dedup_bam_index,
		db_mills=db_mills,
		dbmills_dir=dbmills_dir,
		docker=REPLACE_SENTIEON_DOCKER,
		disk_size=disk_size,
		cluster_config=MEDcluster_config,
		java_heap_gib=med_java_heap_gib
	}

	call BQSR.BQSR as BQSR{
		input:
		fasta=fasta,
		ref_dir=ref_dir,
		realigned_bam=Realigner.realigner_bam,
		realigned_bam_index=Realigner.realigner_bam_index,
		bed=bed_to_interval_list.filtered_bed,
		interval_padding=interval_padding,
		db_mills=db_mills,
		dbmills_dir=dbmills_dir,
		dbsnp=dbsnp,
		dbsnp_dir=dbsnp_dir,
		docker=REPLACE_SENTIEON_DOCKER,
		disk_size=disk_size,
		cluster_config=MEDcluster_config,
		java_heap_gib=med_java_heap_gib
	}

	call Haplotyper.Haplotyper as Haplotyper {
		input:
		fasta=fasta,
		ref_dir=ref_dir,
		recaled_bam=BQSR.recaled_bam,
		recaled_bam_index=BQSR.recaled_bam_index,
		bed=bed_to_interval_list.filtered_bed,
		docker=DEEPVARIANT_DOCKER,
		disk_size=disk_size,
		cluster_config=MEDcluster_config
	}


	call ANNOVAR.ANNOVAR as ANNOVAR {
		input:
		vcf=Haplotyper.vcf,
		hg=hg,
		annovar_database=annovar_database,
		docker=annovar_docker,
		cluster_config=SMALLcluster_config,
		disk_size=disk_size
	}

	if (defined(bed_to_interval_list.filtered_bed)) {
		call filter_vcf.filter_vcf as filter_vcf {
			input:
			vcf=ANNOVAR.multianno_vcf,
			docker=BEDTOOLSdocker,
			bed=bed_to_interval_list.filtered_bed,
			cluster_config=SMALLcluster_config,
			disk_size=disk_size			
		}
	}
}
