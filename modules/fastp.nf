process FASTP {

    tag "${sample}"

    container "docker://quay.io/biocontainers/fastp:0.23.4--h5f740d0_0"

    cpus 4
    memory '8 GB'

    input:
    tuple val(sample), path(read1), path(read2)

    output:
    tuple val(sample),
          path("${sample}_1.trimmed.fastq.gz"),
          path("${sample}_2.trimmed.fastq.gz")

    publishDir "${params.outdir}/fastp", mode: 'copy'

    script:
    """
    fastp \
        -i ${read1} \
        -I ${read2} \
        -o ${sample}_1.trimmed.fastq.gz \
        -O ${sample}_2.trimmed.fastq.gz \
        --thread ${task.cpus} \
        --html ${sample}.fastp.html \
        --json ${sample}.fastp.json
    """
}
