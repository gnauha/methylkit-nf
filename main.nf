nextflow.enable.dsl = 2

/*
 * methylkit-nf: WGBS / EM-seq differential methylation pipeline (methylKit)
 * WF1 data prep + QC -> WF2 DMC/DMR -> WF3 annotation -> WF4 segmentation -> WF5 feature-level
 */

// ---- check required params ----
['analysis_name', 'input_dir', 'ref_dir', 'samplesheet', 'result_dir'].each { p ->
  if (!params[p]) {
    error "Missing required parameter: --${p}  (set it in your config, see conf/examples/)"
  }
}

// --------------------
// PROCESS: WORKFLOW1a DATA
// --------------------
process RUN_PREP_DATA {

  tag "workflow1 data"

  publishDir "${params.analysis_dir}", mode: 'copy', overwrite: true, pattern: "*.html"
  publishDir "${params.analysis_dir}", mode: 'copy', overwrite: true, pattern: "Methylkit_workflow_1_data_preparation_and_QC"

  input:
    path rmd_file

  output:
    path "Methylkit_workflow_1a_data_preparation.html", emit: wf1_report
    path "Methylkit_workflow_1_data_preparation_and_QC", emit: workflow1_dir

  script:
  """

  Rscript -e "
  rmarkdown::render(
    input = '${rmd_file}',
    params = list(
      analysis_name = '${params.analysis_name}',
      result_dir    = '${params.result_dir}',
      pipeline_dir  = '${projectDir}',
      input_dir     = '${params.input_dir}',
      ref_dir       = '${params.ref_dir}',
      samplesheet   = '${params.samplesheet}',
      comparison_mode = '${params.comparison_mode}',

      subset_exp    = '${params.subset_exp}',
      genes_to_keep = '${params.genes_to_keep}',
      treatment     = '${params.treatment}',
      cov_group     = '${params.cov_group}',
      sample_type   = '${params.sample_type}',

      min_cov           = ${params.min_cov},
      min_per_group     = ${params.min_per_group},
      override_lo_count = ${params.override_lo_count}
      
    ),
    clean = TRUE
  )
  "
  """
}

// --------------------
// PROCESS: WORKFLOW1b FILTER
// --------------------
process RUN_PREP_FILTER {

  tag "workflow1 filter"

  publishDir "${params.analysis_dir}", mode: 'copy', overwrite: false, pattern: "*.html"
  publishDir "${params.analysis_dir}", mode: 'copy', overwrite: true, pattern: "Methylkit_workflow_1_data_preparation_and_QC"

  input:
    path rmd_file
    path workflow1_dir

  output:
    path "Methylkit_workflow_1b_filtering.html", emit: wf1_report
    path "Methylkit_workflow_1_data_preparation_and_QC", emit: workflow1_dir

  script:
  """

  Rscript -e "
  rmarkdown::render(
    input = '${rmd_file}',
    params = list(
      analysis_name = '${params.analysis_name}',
      result_dir    = '${params.result_dir}',
      pipeline_dir  = '${projectDir}',
      input_dir     = '${params.input_dir}',
      ref_dir       = '${params.ref_dir}',
      samplesheet   = '${params.samplesheet}',
      comparison_mode = '${params.comparison_mode}',

      subset_exp    = '${params.subset_exp}',
      genes_to_keep = '${params.genes_to_keep}',
      treatment     = '${params.treatment}',
      cov_group     = '${params.cov_group}',
      sample_type   = '${params.sample_type}',

      min_cov           = ${params.min_cov},
      min_per_group     = ${params.min_per_group},
      override_lo_count = ${params.override_lo_count},
      workflow1_dir     = '${workflow1_dir}'
    ),
    clean = TRUE
  )
  "
  """
}

// --------------------
// PROCESS: WORKFLOW1c QC
// --------------------
process RUN_PREP_QC {

  tag "workflow1 QC"

  publishDir "${params.analysis_dir}", mode: 'copy', overwrite: true

  input:
    path rmd_file
    path workflow1_dir

  output:
    path "Methylkit_workflow_1c_QC.html", emit: wf1_report
    path "Methylkit_workflow_1_data_preparation_and_QC", emit: workflow1_dir

  script:
  """

  Rscript -e "
  rmarkdown::render(
    input = '${rmd_file}',
    params = list(
      analysis_name = '${params.analysis_name}',
      result_dir    = '${params.result_dir}',
      pipeline_dir  = '${projectDir}',
      input_dir     = '${params.input_dir}',
      ref_dir       = '${params.ref_dir}',
      samplesheet   = '${params.samplesheet}',
      comparison_mode = '${params.comparison_mode}',

      subset_exp    = '${params.subset_exp}',
      genes_to_keep = '${params.genes_to_keep}',
      treatment     = '${params.treatment}',
      cov_group     = '${params.cov_group}',
      sample_type   = '${params.sample_type}',

      min_cov           = ${params.min_cov},
      min_per_group     = ${params.min_per_group},
      override_lo_count = ${params.override_lo_count},
      workflow1_dir     = '${workflow1_dir}'
    ),
    clean = TRUE
  )
  "
  """
}

// --------------------
// PROCESS: WORKFLOW2
// --------------------
process RUN_DMR {

  tag "workflow2 DMR"

  publishDir "${params.analysis_dir}", mode: 'copy', overwrite: true

  input:
    path rmd_file
    path workflow1_dir
    path wf1_report

  output:
    path "Methylkit_workflow_2_differential_methylation_analysis.html", emit: wf2_report
    path "Methylkit_workflow_2_differential_methylation_analysis", emit: workflow2_dir
    
  script:
  """
  
  Rscript -e "
  rmarkdown::render(
    input = '${rmd_file}',
    params = list(
      analysis_name = '${params.analysis_name}',
      result_dir    = '${params.result_dir}',
      pipeline_dir = '${projectDir}',
      input_dir    = '${params.input_dir}',
      ref_dir      = '${params.ref_dir}',
      comparison_mode = '${params.comparison_mode}',
      
      workflow1_dir  = '${workflow1_dir}',
      
      treatment  = '${params.treatment}',
      cov_group     = '${params.cov_group}',
      covariate_cols = '${params.covariate_cols}'
    ),
    clean = TRUE
  )
  "
  """
}

// --------------------
// PROCESS: WORKFLOW3
// --------------------
process RUN_ANNOTATION {

  tag "workflow3 annotation"

  publishDir "${params.analysis_dir}", mode: 'copy', overwrite: true

  input:
    path rmd_file
    path workflow1_dir 
    path wf2_report
    path workflow2_dir

  output:
    path "Methylkit_workflow_3_dmc_dmr_annotation.html", emit: wf3_report
    path "Methylkit_workflow_3_dmc_dmr_annotation", emit: workflow3_dir    
 
  script:
  """

  Rscript -e "
  rmarkdown::render(
    input = '${rmd_file}',
    params = list(
      analysis_name = '${params.analysis_name}',
      result_dir    = '${params.result_dir}',
      pipeline_dir = '${projectDir}',
      input_dir    = '${params.input_dir}',
      ref_dir      = '${params.ref_dir}',
      
      workflow1_dir  = '${workflow1_dir}',
      wf2_report = '${wf2_report}',
      workflow2_dir  = '${workflow2_dir}',
      
      cov_group     = '${params.cov_group}',
      treatment       = '${params.treatment}',
      comparison_mode = '${params.comparison_mode}'
    ),
    clean = TRUE
  )
  "
  """
}

// --------------------
// PROCESS: WORKFLOW4
// --------------------
process RUN_SEGMENTATION {

  tag "workflow4 segmentation"

  publishDir "${params.analysis_dir}", mode: 'copy', overwrite: true

  input:
    path rmd_file
    path workflow1_dir
    path wf3_report
    path workflow2_dir

  output:
    path "Methylkit_workflow_4_methylation_domain_segmentation*.html", emit: wf4_report
    path "Methylkit_workflow_4_methylation_domain_segmentation", emit: workflow4_dir

  script:
  """

  Rscript -e "
  rmarkdown::render(
    input = '${rmd_file}',
    params = list(
      analysis_name = '${params.analysis_name}',
      result_dir    = '${params.result_dir}',
      pipeline_dir = '${projectDir}',
      input_dir    = '${params.input_dir}',
      ref_dir      = '${params.ref_dir}',

      workflow1_dir  = '${workflow1_dir}',
      wf3_report  = '${wf3_report}',
      workflow2_dir  = '${workflow2_dir}',
      
      cov_group     = '${params.cov_group}',
      treatment  = '${params.treatment}',
      G_final_WT    = ${params.G_final_WT},
      G_final_KO    = ${params.G_final_KO},
      G_final_DIFF  = ${params.G_final_DIFF},
      min_recip     = ${params.min_recip},
      comparison_mode = '${params.comparison_mode}',
      wf4_comparison  = '${params.wf4_comparison}'
    ),
    clean = TRUE
  )
  "
  """
}

// --------------------
// PROCESS: WORKFLOW5
// --------------------
process RUN_FEATURE {

  tag "workflow5 feature"

  publishDir "${params.analysis_dir}", mode: 'copy', overwrite: true

  input:
    path rmd_file
    path workflow1_dir
    path wf4_report

  output:
    path "Methylkit_workflow_5_feature_based_differential_methylation.html", emit: wf5_report
    path "Methylkit_workflow_5_feature_based_differential_methylation", emit: workflow5_dir  
 
  script:
  """

  Rscript -e "
  rmarkdown::render(
    input = '${rmd_file}',
    params = list(
      analysis_name = '${params.analysis_name}',
      result_dir    = '${params.result_dir}',
      pipeline_dir = '${projectDir}',
      input_dir    = '${params.input_dir}',
      ref_dir      = '${params.ref_dir}',

      workflow1_dir  = '${workflow1_dir}',
            
      treatment  = '${params.treatment}',
      comparison_mode = '${params.comparison_mode}'  
  ),
    clean = TRUE
  )
  "
  """
}

// --------------------
// WRAPPER: WORKFLOW1
// --------------------

workflow PREP_WORKFLOW {

  take:
  rmd_wf1a
  rmd_wf1b
  rmd_wf1c

  main:
  RUN_PREP_DATA(rmd_wf1a)
  RUN_PREP_FILTER(rmd_wf1b, RUN_PREP_DATA.out.workflow1_dir)
  RUN_PREP_QC(rmd_wf1c, RUN_PREP_FILTER.out.workflow1_dir)

  emit:
  wf1_report    = RUN_PREP_QC.out.wf1_report
  workflow1_dir = RUN_PREP_QC.out.workflow1_dir
}

// --------------------
// WRAPPER: WORKFLOW2
// --------------------
workflow DMR_WORKFLOW {

  take:
  rmd_file
  workflow1_dir
  wf1_report

  main:
  RUN_DMR(rmd_file, workflow1_dir, wf1_report)

  emit:
  wf2_report = RUN_DMR.out.wf2_report
  workflow2_dir = RUN_DMR.out.workflow2_dir
}

// --------------------
// WRAPPER: WORKFLOW3
// --------------------
workflow ANNOTATION_WORKFLOW {

  take:
  rmd_file
  workflow1_dir
  wf2_report
  workflow2_dir
  

  main:
  RUN_ANNOTATION(rmd_file, workflow1_dir, wf2_report, workflow2_dir)
  
  emit:
  wf3_report = RUN_ANNOTATION.out.wf3_report
  workflow3_dir = RUN_ANNOTATION.out.workflow3_dir
  
}


// --------------------
// WRAPPER: WORKFLOW4
// --------------------

workflow SEGMENTATION_WORKFLOW{

  take:
  rmd_file
  workflow1_dir
  wf3_report
  workflow2_dir

  main:
  RUN_SEGMENTATION(rmd_file, workflow1_dir, wf3_report, workflow2_dir)
  
  emit:
  wf4_report = RUN_SEGMENTATION.out.wf4_report
  workflow4_dir = RUN_SEGMENTATION.out.workflow4_dir 
}

// --------------------
// WRAPPER: WORKFLOW5
// --------------------
workflow FEATURE_WORKFLOW {

  take:
  rmd_file
  workflow1_dir
  wf4_report

  main:
  RUN_FEATURE(rmd_file, workflow1_dir, wf4_report)

  emit:
  wf5_report = RUN_FEATURE.out.wf5_report
  workflow5_dir = RUN_FEATURE.out.workflow5_dir
}


// --------------------
// ENTRY WORKFLOW
// --------------------
workflow {

  // Rmd input
  rmd_wf1a = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_1a_data_preparation.Rmd"))
  rmd_wf1b = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_1b_filtering.Rmd"))
  rmd_wf1c = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_1c_QC.Rmd"))
  rmd_wf2 = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_2_differential_methylation_analysis.Rmd"))
  rmd_wf3 = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_3_dmc_dmr_annotation.Rmd"))
  rmd_wf4 = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_4_methylation_domain_segmentation.Rmd"))
  rmd_wf5 = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_5_feature_based_differential_methylation.Rmd"))
  
  
  // run workflow1
  wf1 = PREP_WORKFLOW(rmd_wf1a, rmd_wf1b, rmd_wf1c)
  // run workflow2 
  wf2 = DMR_WORKFLOW(rmd_wf2, wf1.workflow1_dir, wf1.wf1_report)
  // Connect workflow3
  wf3 = ANNOTATION_WORKFLOW(rmd_wf3, wf1.workflow1_dir, wf2.wf2_report, wf2.workflow2_dir)
  // Connect workflow4
  wf4 = SEGMENTATION_WORKFLOW(rmd_wf4, wf1.workflow1_dir, wf3.wf3_report, wf2.workflow2_dir)
  // Connect workflow 5 
  wf5 =  FEATURE_WORKFLOW(rmd_wf5, wf1.workflow1_dir, wf4.wf4_report)
 }
 
 
// --------------------
// INDIVIDUAL ENTRY WORKFLOWS (DEV MODE)
// --------------------

// ---- WF1 only ----
workflow wf1_only {
  rmd_wf1a = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_1a_data_preparation.Rmd"))
  rmd_wf1b = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_1b_filtering.Rmd"))
  rmd_wf1c = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_1c_QC.Rmd"))
  PREP_WORKFLOW(rmd_wf1a, rmd_wf1b, rmd_wf1c)
}

// ---- WF1 filter only ----
workflow wf1_filter_only {
  rmd_wf1b = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_1b_filtering.Rmd"))
  Channel
    .fromPath("${params.analysis_dir}/Methylkit_workflow_1_data_preparation_and_QC", checkIfExists: true)
    .set { workflow1_dir_ch }
  RUN_PREP_FILTER(rmd_wf1b, workflow1_dir_ch)
}

// ---- WF1 QC only ----
workflow wf1_qc_only {
  rmd_wf1c = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_1c_QC.Rmd"))
  Channel
    .fromPath("${params.analysis_dir}/Methylkit_workflow_1_data_preparation_and_QC", checkIfExists: true)
    .set { workflow1_dir_ch }
  RUN_PREP_QC(rmd_wf1c, workflow1_dir_ch)
}

// ---- WF2 only ----
workflow wf2_only {

  rmd_wf2 = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_2_differential_methylation_analysis.Rmd"))

  Channel
    .fromPath("${params.analysis_dir}/Methylkit_workflow_1_data_preparation_and_QC", checkIfExists: true)
    .set { workflow1_dir_ch }

  Channel
    .fromPath("${params.analysis_dir}/*.html", checkIfExists: true)
    .set { wf1_report_ch }

  DMR_WORKFLOW(rmd_wf2, workflow1_dir_ch, wf1_report_ch)
}


// ---- WF3 only ----
workflow wf3_only {

  rmd_wf3 = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_3_dmc_dmr_annotation.Rmd"))

  Channel
    .fromPath("${params.analysis_dir}/Methylkit_workflow_1_data_preparation_and_QC", checkIfExists: true)
    .set { workflow1_dir_ch }

  Channel
    .fromPath("${params.analysis_dir}/*.html", checkIfExists: true)
    .set { wf2_report_ch }

  Channel
    .fromPath("${params.analysis_dir}/Methylkit_workflow_2_differential_methylation_analysis", checkIfExists: true)
    .set { workflow2_dir_ch }

  ANNOTATION_WORKFLOW(rmd_wf3, workflow1_dir_ch, wf2_report_ch, workflow2_dir_ch)
}


// ---- WF4 only ----
workflow wf4_only {

  rmd_wf4 = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_4_methylation_domain_segmentation.Rmd"))

  Channel
    .fromPath("${params.analysis_dir}/Methylkit_workflow_1_data_preparation_and_QC", checkIfExists: true)
    .set { workflow1_dir_ch }

  Channel
    .fromPath("${params.analysis_dir}/*.html", checkIfExists: true)
    .set { wf3_report_ch }

  Channel
    .fromPath("${params.analysis_dir}/Methylkit_workflow_2_differential_methylation_analysis", checkIfExists: true)
    .set { workflow2_dir_ch }

  SEGMENTATION_WORKFLOW(rmd_wf4, workflow1_dir_ch, wf3_report_ch, workflow2_dir_ch)
}


// ---- WF5 only ----
workflow wf5_only {

  rmd_wf5 = Channel.of(file("${projectDir}/rmd/Methylkit_workflow_5_feature_based_differential_methylation.Rmd"))

  Channel
    .fromPath("${params.analysis_dir}/Methylkit_workflow_1_data_preparation_and_QC", checkIfExists: true)
    .set { workflow1_dir_ch }

  Channel
    .fromPath("${params.analysis_dir}/*.html", checkIfExists: true)
    .set { wf4_report_ch }

  FEATURE_WORKFLOW(rmd_wf5, workflow1_dir_ch, wf4_report_ch)
}

// run individually: nextflow run . -entry wf5_only
