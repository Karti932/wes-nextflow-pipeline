nextflow.enable.dsl=2

include { FASTQC }   from './modules/fastqc.nf'
include { BWA_ALIGN } from './modules/bwa_align.nf'
include { SORT_BAM } from './modules/samtools_sort.nf'
include { MARKDUP } from './modules/markdup.nf'
include { INDEX_BAM } from './modules/index_bam.nf'
include { HAPLOTYPECALLER } from './modules/haplotypecaller.nf'

params.reads = params.reads ?: null
params.reference_dir = params.reference_dir ?: null
params.outdir = params.outdir ?: "results"

if (!params.reads)
    error "Please provide --reads"

if (!params.reference_dir)
    error "Please provide --reference_dir"

workflow {

    reads_ch = Channel.fromFilePairs(params.reads, flat: true)

    reference_dir = file(params.reference_dir)

    FASTQC(reads_ch)

    aligned = BWA_ALIGN(reads_ch, reference_dir)

    sorted = SORT_BAM(aligned)
    
    marked = MARKDUP(sorted)

    indexed = INDEX_BAM(marked)

    variants = HAPLOTYPECALLER(indexed, reference_dir)
}
