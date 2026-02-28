nextflow.enable.dsl=2

include { FASTQC }        from './modules/fastqc.nf'
include { BWA_ALIGN }     from './modules/bwa_align.nf'
include { SORT_BAM }      from './modules/samtools_sort.nf'
include { MARKDUP }       from './modules/markdup.nf'
include { INDEX_BAM }     from './modules/index_bam.nf'
include { HAPLOTYPECALLER } from './modules/haplotypecaller.nf'
include { DEEPVARIANT }   from './modules/deepvariant.nf'

params.reads = params.reads ?: null
params.reference_dir = params.reference_dir ?: null
params.outdir = params.outdir ?: "results"
params.variant_caller = params.variant_caller ?: "gatk"

if (!params.reads)
    error "Please provide --reads"

if (!params.reference_dir)
    error "Please provide --reference_dir"

workflow {

    reads_ch = Channel.fromFilePairs(params.reads, flat: true)
    reference_dir = file(params.reference_dir)

    /*
     * Alignment + BAM processing
     */
    FASTQC(reads_ch)

    aligned = BWA_ALIGN(reads_ch, reference_dir)
    sorted  = SORT_BAM(aligned)
    marked  = MARKDUP(sorted)
    indexed = INDEX_BAM(marked)

    /*
     * Variant Calling Logic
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
