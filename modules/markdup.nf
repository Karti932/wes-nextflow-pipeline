process MARKDUP {

    tag "${sample}"

    container "quay.io/biocontainers/samtools:1.17--h00cdaf9_0"

    input:
    tuple val(sample), path(namesorted_bam)

    output:
    tuple val(sample), path("${sample}.markdup.bam")

    publishDir "${params.outdir}/markdup", mode: 'copy'

    script:
    """
    # Step 1: Fixmate
    samtools fixmate -@ ${task.cpus} -m \
        ${namesorted_bam} \
        ${sample}.fixmate.bam

    # Step 2: Coordinate sort
    samtools sort -@ ${task.cpus} \
        -o ${sample}.positionsorted.bam \
        ${sample}.fixmate.bam

    # Step 3: Mark duplicates
    samtools markdup -@ ${task.cpus} \
        ${sample}.positionsorted.bam \
        ${sample}.markdup.bam
    """
}
