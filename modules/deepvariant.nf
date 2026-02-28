process DEEPVARIANT {

    tag "${sample}"

    container "docker://google/deepvariant:1.6.0"

    cpus 8
    memory '16 GB'

    input:
    tuple val(sample), path(markdup_bam), path(bai)
    path reference_dir

    output:
    tuple val(sample), path("${sample}.deepvariant.vcf.gz")

    publishDir "${params.outdir}/deepvariant", mode: 'copy'

    script:
    """
    cp -r ${reference_dir}/* .

    REF=\$(ls *.fa)

    /opt/deepvariant/bin/run_deepvariant \
        --model_type=WES \
        --ref=\$REF \
        --reads=${markdup_bam} \
        --output_vcf=${sample}.deepvariant.vcf.gz \
        --num_shards=${task.cpus}
    """
}
