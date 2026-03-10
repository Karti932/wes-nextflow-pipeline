process HAPLOTYPECALLER {

    tag "${sample}"

    container "broadinstitute/gatk:4.4.0.0"

    input:
    tuple val(sample), path(markdup_bam), path(bai)
    path reference_dir

    output:
    tuple val(sample), path("${sample}.vcf.gz")

    publishDir "${params.outdir}/variants", mode: 'copy'

    script:
    """
    cp -r ${reference_dir}/* .

    REF=\$(ls *.fa)

    gatk HaplotypeCaller \
        -R \$REF \
        -I ${markdup_bam} \
        -O ${sample}.vcf.gz \
        --native-pair-hmm-threads ${task.cpus}
    """
}
