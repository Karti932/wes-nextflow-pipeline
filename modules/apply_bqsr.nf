process APPLY_BQSR {

    tag "$sample"

    input:
    tuple val(sample), path(bam)
    path recal_table

    output:
    tuple val(sample), path("${sample}.recal.bam")

    script:
    """
    gatk ApplyBQSR \
        -R ${params.reference} \
        -I ${bam} \
        --bqsr-recal-file ${recal_table} \
        -O ${sample}.recal.bam
    """
}
