nextflow.enable.dsl=2

/*
 * =============================
 * Module Includes
 * =============================
 */

include { FASTP }            from './modules/fastp.nf'
include { FASTQC }           from './modules/fastqc.nf'
include { BWA_ALIGN }        from './modules/bwa_align.nf'
include { SORT_BAM }         from './modules/samtools_sort.nf'
include { MARKDUP }          from './modules/markdup.nf'
include { INDEX_BAM }        from './modules/index_bam.nf'

include { BASE_RECALIBRATOR } from './modules/base_recalibrator.nf'
include { APPLY_BQSR }        from './modules/apply_bqsr.nf'

include { HAPLOTYPECALLER }  from './modules/haplotypecaller.nf'
include { DEEPVARIANT }      from './modules/deepvariant.nf'

include { ANNOTATION }       from './modules/annotation.nf'
include { MULTIQC }          from './modules/multiqc.nf'


/*
 * =============================
 * Parameters
 * =============================
 */

params.reads           = params.reads ?: null
params.reference_dir   = params.reference_dir ?: null
params.outdir          = params.outdir ?: "results"
params.variant_caller  = params.variant_caller ?: "gatk"
params.trim            = params.trim ?: true

if (!params.reads)
    error "Please provide --reads"

if (!params.reference_dir)
    error "Please provide --reference_dir"


/*
 * =============================
 * Workflow
 * =============================
 */

workflow {

    reads_ch = Channel.fromFilePairs(params.reads, flat: true)

    reference_dir = file(params.reference_dir)

    /*
     * Step 1: fastp (optional trimming)
     */

    if (params.trim) {
        processed_reads = FASTP(reads_ch)
    } else {
        processed_reads = reads_ch
    }

    /*
     * Step 2: FASTQC
     */

    fastqc_results = FASTQC(processed_reads)

    /*
     * Step 3: Alignment
     */

    aligned = BWA_ALIGN(processed_reads, reference_dir)

    /*
     * Step 4: BAM processing
     */

    sorted  = SORT_BAM(aligned)

    marked  = MARKDUP(sorted)

    indexed = INDEX_BAM(marked)


    /*
     * Step 5: BQSR (Sarek style)
     */

    recal_table = BASE_RECALIBRATOR(indexed, reference_dir)

    recal_bam   = APPLY_BQSR(indexed, recal_table, reference_dir)


    /*
     * Step 6: Variant calling
     */

    if (params.variant_caller == "gatk") {

        variants = HAPLOTYPECALLER(recal_bam, reference_dir)

    } 
    else if (params.variant_caller == "deepvariant") {

        variants = DEEPVARIANT(recal_bam, reference_dir)

    } 
    else if (params.variant_caller == "both") {

        gatk_variants  = HAPLOTYPECALLER(recal_bam, reference_dir)

        dv_variants    = DEEPVARIANT(recal_bam, reference_dir)

    } 
    else {

        error "Invalid --variant_caller value. Use: gatk | deepvariant | both"

    }


    /*
     * Step 7: Annotation
     */

    annotated = ANNOTATION(variants)


    /*
     * Step 8: MultiQC report
     */

    MULTIQC(fastqc_results)

}
