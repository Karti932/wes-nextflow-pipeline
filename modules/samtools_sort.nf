process SORT_BAM {

    tag "${sample}"

    container "quay.io/biocontainers/samtools:1.17--h00cdaf9_0"

    input:
    tuple val(sample), path(sam_file)

    output:
    tuple val(sample), path("${sample}.namesorted.bam")

    publishDir "${params.outdir}/sorted_bam", mode: 'copy'

    script:
    """
    samtools view -@ ${task.cpus} -bS ${sam_file} | \
    samtools sort -@ ${task.cpus} -n -o ${sample}.namesorted.bam
    """
}
