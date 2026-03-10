process DEEPVARIANT {

    tag "${sample}"

    container "google/deepvariant:1.6.0"

    input:
    tuple val(sample), path(markdup_bam), path(bai)
    path reference_dir

    output:
    tuple val(sample), path("${sample}.deepvariant.vcf.gz")

    publishDir "${params.outdir}/deepvariant", mode: 'copy'

    script:
    """
    # Copy reference files locally
    cp -r ${reference_dir}/* .

    REF=\$(ls *.fa)

    # Run DeepVariant
    run_deepvariant \
        --model_type=WES \
        --ref=\$REF \
        --reads=${markdup_bam} \
        --output_vcf=${sample}.deepvariant.vcf.gz \
        --num_shards=${task.cpus}
    """
}
