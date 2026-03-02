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
include { HAPLOTYPECALLER }  from './modules/haplotypecaller.nf'
include { DEEPVARIANT }      from './modules/deepvariant.nf'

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
     * Step 1: fastp (first step)
     */
    if (params.trim) {
        processed_reads = FASTP(reads_ch)
    } else {
        processed_reads = reads_ch
    }

    /*
     * Step 2: FASTQC on processed reads
     */
    FASTQC(processed_reads)

    /*
     * Step 3: Alignment + BAM processing
     */
    aligned = BWA_ALIGN(processed_reads, reference_dir)
    sorted  = SORT_BAM(aligned)
    marked  = MARKDUP(sorted)
    indexed = INDEX_BAM(marked)

    /*
     * Step 4: Variant calling
     */
    if (params.variant_caller == "gatk") {

        HAPLOTYPECALLER(indexed, reference_dir)

    } else if (params.variant_caller == "deepvariant") {

        DEEPVARIANT(indexed, reference_dir)

    } else if (params.variant_caller == "both") {

        HAPLOTYPECALLER(indexed, reference_dir)
        DEEPVARIANT(indexed, reference_dir)

    } else {

        error "Invalid --variant_caller value. Use: gatk | deepvariant | both"

    }
}
