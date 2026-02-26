process FASTQC {

    tag "${sample}"

    container "docker://biocontainers/fastqc:v0.11.9_cv8"

    input:
    tuple val(sample), path(read1), path(read2)

    output:
    path "*_fastqc.zip"
    path "*_fastqc.html"

    publishDir "${params.outdir}/fastqc", mode: 'copy'

    script:
    """
    fastqc ${read1} ${read2} -o .
    """
}
