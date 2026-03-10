process BWA_ALIGN {

    tag "${sample}"

    container "biocontainers/bwa:v0.7.17_cv1"

    input:
    tuple val(sample), path(read1), path(read2)
    path reference_dir

    output:
    tuple val(sample), path("${sample}.sam")

    publishDir "${params.outdir}/alignment", mode: 'copy'

    script:
    """
    # Copy reference genome files
    cp -r ${reference_dir}/* .

    # Detect reference FASTA
    REF=\$(ls *.fa)

    # Run BWA MEM with read group information required for GATK
    bwa mem -t ${task.cpus} \
        -R "@RG\\tID:${sample}\\tSM:${sample}\\tPL:ILLUMINA" \
        \$REF ${read1} ${read2} > ${sample}.sam
    """
}
