process ANNOTATION {

    tag "$sample"

    input:
    tuple val(sample), path(vcf)

    output:
    tuple val(sample), path("${sample}.annotated.vcf")

    script:
    """
    vep \
      -i ${vcf} \
      -o ${sample}.annotated.vcf \
      --cache \
      --assembly GRCh38
    """
}
