rule fastqc:
    input:
        rawread="data/{sample}_{read}.fastq.gz"
    output:
        zip ="pre-analysis/{sample}/fastqc/{sample}_{read}_fastqc.zip",
        html="pre-analysis/{sample}/fastqc/{sample}_{read}_fastqc.html"
    threads: 1
    
    conda:
        "../envs/ngsmo.yaml"

    params:
        path="pre-analysis/{sample}/fastqc/"
    shell:
        "fastqc {input.rawread} --threads {threads} -o {params.path}"

rule assembleStats:
    input:
        summaries = expand("pre-analysis/{sample}/bowtie2/unfiltered_aligned.txt", sample=Sample),
        dup_files = expand("pre-analysis/{sample}/bowtie2/dupMetrics.tsv", sample=Sample),
        rmdup_files = expand("pre-analysis/{sample}/bowtie2/dupMetricsFiltered.tsv", sample=Sample)
    output:
        "pre-analysis/alignment_stats.csv"
    params:
        samples = Sample

    conda:
        "../envs/r.yaml"

    script:
        "../scripts/bowtie_alignment_stats.R"
    