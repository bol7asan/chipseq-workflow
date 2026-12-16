# ruleorder: macs_narrow > macs_broad
rule macs_narrow:
    input:
        treatment="pre-analysis/{sample}/bowtie2/aligned.primary.rmdup.bam",
        control=control_bam,
        blacklist=config["ref"]["blacklist"]

    output:
        multiext("pre-analysis/{sample}/macs/narrow/{sample}_","peaks.narrowPeak","summits.bed","peaks.xls","peaks.filtered.narrowPeak")

    params:
        macs=lambda wc: "callpeak -q {} -f {} -g {}".format(
            config["macs"]["narrow_cutoff"],
            "BAMPE" if len(reads(wc.sample)) == 2 else "BAM",
            config["macs"]["genome_size"]),
        outdir="pre-analysis/{sample}/macs/narrow"

    threads: 6

    log:
        "pre-analysis/{sample}/logs/macs3.log"


    conda:
        "../envs/macs3.yaml"

    shell:
        """
        macs3 {params.macs} -t {input.treatment} -c {input.control} -n {wildcards.sample} --outdir {params.outdir} 2> {log}
        sed -i -r '/(chrX|chrM|chrUn)/d' {params.outdir}/{wildcards.sample}_peaks.narrowPeak
        bedtools intersect -a {params.outdir}/{wildcards.sample}_peaks.narrowPeak -b {input.blacklist} -v > {params.outdir}/{wildcards.sample}_peaks.filtered.narrowPeak
        """



rule macs_broad:
    input:
        treatment="pre-analysis/{sample}/bowtie2/aligned.primary.rmdup.bam",
        control=control_bam,
        blacklist=config["ref"]["blacklist"]

    output:
        multiext("pre-analysis/{sample}/macs/broad/{sample}_","peaks.broadPeak","peaks.gappedPeak","peaks.xls","peaks.filtered.broadPeak")

    params:
        macs=lambda wc: "callpeak --broad --broad-cutoff {} -f {} -g {}".format(
            config["macs"]["broad_cutoff"],
            "BAMPE" if len(reads(wc.sample)) == 2 else "BAM",
            config["macs"]["genome_size"]),
        outdir="pre-analysis/{sample}/macs/broad"

    threads: 6

    log:
        "pre-analysis/{sample}/logs/macs3.log"

    conda:
        "../envs/macs3.yaml"

    shell:
        """
        macs3 {params.macs} -t {input.treatment} -c {input.control} -n {wildcards.sample} --outdir {params.outdir} 2> {log}
        sed -i -r '/(chrX|chrM|chrUn)/d' {params.outdir}/{wildcards.sample}_peaks.broadPeak
        bedtools intersect -a {params.outdir}/{wildcards.sample}_peaks.broadPeak -b {input.blacklist} -v > {params.outdir}/{wildcards.sample}_peaks.filtered.broadPeak

        """
