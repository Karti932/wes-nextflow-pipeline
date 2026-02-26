process MARKDUP {

    tag "${sample}"

    container "docker://biocontainers/samtools:v1.17-1-deb_cv1"

    input:
    tuple val(sample), path(sorted_bam)

    output:
    tuple val(sample), path("${sample}.markdup.bam")

    publishDir "${params.outdir}/markdup", mode: 'copy'

    script:
    """
    samtools index ${sorted_bam}

    samtools markdup ${sorted_bam} ${sample}.markdup.bam
    """
}
