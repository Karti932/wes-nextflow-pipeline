process INDEX_BAM {

    tag "${sample}"

    container "docker://biocontainers/samtools:v1.17-1-deb_cv1"

    input:
    tuple val(sample), path(markdup_bam)

    output:
    tuple val(sample), path(markdup_bam), path("${markdup_bam}.bai")

    publishDir "${params.outdir}/index", mode: 'copy'

    script:
    """
    samtools index ${markdup_bam}
    """
}
