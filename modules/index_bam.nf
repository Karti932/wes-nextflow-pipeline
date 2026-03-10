process INDEX_BAM {

    tag "${sample}"

    container "quay.io/biocontainers/samtools:1.17--h00cdaf9_0"

    input:
    tuple val(sample), path(markdup_bam)

    output:
    tuple val(sample), path(markdup_bam), path("${markdup_bam}.bai")

    publishDir "${params.outdir}/index", mode: 'copy'

    script:
    """
    samtools index -@ ${task.cpus} ${markdup_bam}
    """
}
