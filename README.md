## ChIP-Seq Workflow

Snakemake workflow for ChIP-seq and CUT&RUN: FastQC, bowtie2, duplicate
marking and filtering, MACS3 peak calling with the ENCODE blacklist removed,
CPM-normalised bigWigs and a UCSC track hub.

Broad or narrow peak calling is picked per sample from the mark lists in
`config/config.yaml`, so adding a sample means editing the sample sheet.

### Setup

Needs snakemake (>=8), pandas and conda. Environments are built from
`workflow/envs/` on the first run.

- FASTQ files go in `data/`, named `<sample>_R1.fastq.gz` (and `_R2` for
  paired-end; paired-end is detected from that file).
- A bowtie2 index and the ENCODE blacklist go in `resources/`.
- Edit `config/config.yaml` and `config/samples.tsv`.

### Sample sheet

`config/samples.tsv` is tab separated:

```
sample          mark       control
H3K27ac_rep1    H3K27AC    IgG
H3K27me3_rep1   H3K27ME3   IgG
IgG
```

`control` is the sample MACS3 uses with `-c`. Leave it empty for the IgG or
input samples; they are aligned and tracked but not peak called. `mark` is
matched against `macs.broad` and `macs.narrow` in the config.

### Running

```
snakemake -s workflow/Snakefile --cores 8 --use-conda -n
snakemake -s workflow/Snakefile --cores 8 --use-conda
```

Output goes to `pre-analysis/`. `pre-analysis/alignment_stats.csv` has
sequencing depth, alignment rate and duplication per sample.

### Testing

`.test/` holds a three sample sheet with empty FASTQs, enough for a dry run to
check the DAG. CI runs it on every push.

```
snakemake -s workflow/Snakefile --directory .test --configfile .test/config.yaml --cores 1 -n
```
