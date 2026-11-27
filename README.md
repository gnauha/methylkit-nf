# methylkit-nf

A Nextflow pipeline for **differential DNA methylation analysis of WGBS / EM-seq data**, built on [methylKit](https://bioconductor.org/packages/methylKit/). It takes Bismark coverage files and runs QC, differential methylation (CpG and tile level), genomic annotation, methylation-domain segmentation, and feature-level methylation analysis, producing an HTML report at each step.

It supports both **pairwise** (WT vs KO) and **multigroup** designs (e.g. WT vs maternal KO vs maternal-zygotic KO), runs locally or on a SLURM cluster, and adapts filtering and statistics to sequencing depth through coverage-specific policies, so low-coverage data (1–3x) is handled differently from deeper data.

> Status: **v0.1, early release.** The pipeline has been used on real mouse EM-seq data across several pairwise and multigroup designs. Packaging (container, test dataset, CI) is in progress.

## Workflow

```mermaid
flowchart LR
    A[Bismark .cov files<br/>+ samplesheet] --> WF1
    subgraph WF1[WF1 Data prep and QC]
      direction TB
      W1a[1a: methRead, coverage filter,<br/>normalize, unite CpG + tiles] --> W1b[1b: chromosome and<br/>per-group filtering] --> W1c[1c: QC: PCA, correlation,<br/>coverage stats]
    end
    WF1 --> WF2[WF2 Differential methylation<br/>calculateDiffMeth, DMC / DMR tables]
    WF2 --> WF3[WF3 Annotation<br/>gene parts, CpG islands, TEs,<br/>enhancers, bp enrichment]
    WF1 --> WF4
    WF2 --> WF4[WF4 Segmentation<br/>methSeg domains, state<br/>transitions WT to KO]
    WF1 --> WF5[WF5 Feature-level methylation<br/>per sample / region / feature class]
```

| Step | What it does | Main outputs |
|---|---|---|
| **WF1** Data prep & QC | Sample subsetting from samplesheet, `methRead`, coverage filtering and normalization (policy depends on coverage group), `unite` at CpG and tile level, chromosome and per-group filters, QC | `methylBase` objects, QC plots, coverage stats |
| **WF2** Differential methylation | `calculateDiffMeth` (Fisher / logistic regression, optional covariates), pairwise contrasts for multigroup designs | DMC / DMR tables, BED files, volcano plots |
| **WF3** Annotation | Overlap of DMCs/DMRs with gene parts, CpG context, transposable element classes and families, enhancers; bp-level enrichment vs genome background | Annotation tables, enrichment plots |
| **WF4** Domain segmentation | `methSeg` change-point segmentation per group and on methylation differences, diagnostic run to choose the number of classes, domain transition analysis | Segment BED/RDS, transition matrices, enrichment |
| **WF5** Feature-level methylation | Methylation summarised per sample, region and feature class with t-test + BH | Sample means, region p-values, effect-size plots |

## Requirements

- [Nextflow](https://www.nextflow.io/) ≥ 23.04
- R ≥ 4.4 with methylKit, genomation, GenomicRanges, GenomicFeatures, rtracklayer, tidyverse, rmarkdown, either:
  - via conda: `-profile conda` uses `envs/environment.yml`, or
  - an existing R installation / environment module (see the `slurm` profile in `nextflow.config`)

## Quick start

```bash
git clone https://github.com/<your-username>/methylkit-nf.git
cd methylkit-nf

# 1. copy an example config and fill in your paths and sample selection
cp conf/examples/pairwise.config my_analysis.config

# 2. run on a SLURM cluster with conda
nextflow run main.nf -profile slurm,conda -c my_analysis.config

# or locally
nextflow run main.nf -profile standard,conda -c my_analysis.config
```

Individual workflows can be re-run from existing results, e.g. `-entry wf4_only`.

## Inputs

**Bismark coverage files** (`*.cov` / `*.cov.gz`) in `input_dir`.

**Samplesheet** (CSV), see `assets/samplesheet_example.csv`:

| Column | Description |
|---|---|
| `sample` | Sample ID |
| `file` | Coverage file name, relative to `input_dir` |
| `exp` | Experiment / batch label, used with `subset_exp` |
| `gene` | Targeted gene, used with `genes_to_keep` |
| `genotype` | `WT` plus KO label(s), e.g. `KO`, or `matKO` / `mzKO` for multigroup |
| `type` | Sample type or stage, used with `sample_type` |
| `median_cov` | Median CpG coverage, used with `min_cov` |
| `sex`, `batch_*` | Optional covariates for WF2 (`covariate_cols`) |

**Reference folder** (`ref_dir`), mm10 by default:

```
Reference/
  UCSC/mm10_refGene_tx.bed
  UCSC/Txdb_mm10_refGene.sqlite
  UCSC/rmsk_mm10_autosome_TEclass_gr.rds
  UCSC/cpg_features_mm10_gr.rds
  Fantom5/F5.mm10.enhancers.gr.rds
```

## Key parameters

| Parameter | Description |
|---|---|
| `comparison_mode` | `pairwise` or `multigroup` |
| `cov_group` | Coverage policy: `1-3`, `3-5`, `5-10`, `>10`. Sets filtering, normalization, test and thresholds |
| `min_per_group` | `min.per.group` for `unite()` |
| `covariate_cols` | Samplesheet columns used as covariates in `calculateDiffMeth` |
| `G_final_WT/KO/DIFF` | Number of segment classes for `methSeg` (choose after the diagnostic run) |
| `wf4_comparison` | Groups compared in segmentation, `<A>_vs_<B>` |

All parameters with defaults are listed in `nextflow.config`.

## Repository layout

```
main.nf               pipeline definition
nextflow.config       default parameters and profiles (standard, slurm, conda)
conf/examples/        example configs (pairwise, multigroup)
rmd/                  one R Markdown report per workflow step
config/               shared R settings (libraries, logging, colors, dirs)
helpers/              reference loading and feature helpers
envs/environment.yml  conda environment
assets/               example samplesheet
```

## Roadmap

- Container (Docker / Singularity)
- Small public test dataset and `-profile test`
- GitHub Actions CI
- Support for other genomes beyond mm10

## License

MIT, see [LICENSE](LICENSE).
