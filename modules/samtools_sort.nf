process SORT_BAM {

    tag "${sample}"

    container "docker://biocontainers/samtools:v1.17-1-deb_cv1"

    input:
    tuple val(sample), path(sam_file)

    output:
    tuple val(sample), path("${sample}.sorted.bam")

    publishDir "${params.outdir}/sorted_bam", mode: 'copy'

    script:
    """
    samtools view -bS ${sam_file} | \
    samtools sort -o ${sample}.sorted.bam
    """
}
