process BASE_RECALIBRATOR {

    tag "$sample"

    input:
    tuple val(sample), path(bam)

    output:
    tuple val(sample), path("recal.table")

    script:
    """
    gatk BaseRecalibrator \
        -I ${bam} \
        -R ${params.reference} \
        --known-sites ${params.dbsnp} \
        -O recal.table
    """
}
