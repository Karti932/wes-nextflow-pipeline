process BWA_ALIGN {

    tag "${sample}"

    container "docker://biocontainers/bwa:v0.7.17_cv1"

    input:
    tuple val(sample), path(read1), path(read2)
    path reference_dir

    output:
    tuple val(sample), path("${sample}.sam")

    publishDir "${params.outdir}/alignment", mode: 'copy'

    script:
    """
    cp -r ${reference_dir}/* .

    REF=\$(ls *.fa)
    bwa mem \$REF ${read1} ${read2} > ${sample}.sam
    """
}
