version 1.1

workflow validate_md5 {
    input {
        File data_table
        String table_name
        Boolean stop_on_fail = false
    }

    call identify_columns {
        input:
            table_name = table_name
    }

    if (identify_columns.check_table) {
        call check_md5 {
            input:
                data_table = data_table,
                file_column = identify_columns.file_column,
                md5_column = identify_columns.md5_column,
                id_column = identify_columns.id_column,
                stop_on_fail = stop_on_fail
        }
    }

    output {
        File? md5_check = check_md5.md5_check
        String? md5_check_status = check_md5.md5_check_status
    }
}


task identify_columns {
    input {
        String table_name
    }

    command <<<
        R << RSCRIPT
        file_cols <- c('aligned_dna_short_read'='aligned_dna_short_read_file',
          'called_variants_dna_short_read'='called_variants_dna_file',
          'aligned_rna_short_read'='aligned_rna_short_read_file',
          'readcounts_rna_short_read'='readcounts_rna_file',
          'outrider_rna_short_read'='outrider_file',
          'aligned_nanopore'='aligned_nanopore_file',
          'called_variants_nanopore'='called_variants_dna_file',
          'aligned_pac_bio'='aligned_pac_bio_file',
          'called_variants_pac_bio'='called_variants_dna_file',
          'aligned_atac_short_read'='aligned_atac_short_read_file',
          'called_peaks_atac_short_read'='called_peaks_file',
          'molecule_file_optical_mapping'='bnx_file',
          'aligned_molecules_optical_mapping'='aligned_molecules_optical_mapping_file',
          'called_variants_optical_mapping'='optical_mapping_vcf_file',
          'aligned_iclr'='aligned_iclr_file',
          'called_variants_iclr'='called_variants_dna_file',
          'aligned_chiatac'='aligned_chiatac_file',
          'called_peaks_chiatac'='called_peaks_file',
          'interaction_loops_chiatac'='interaction_loops_file',
          'contact_map_chiatac'='contact_map_file',
          'raw_olink_proteomics'='raw_file',
          'processed_olink_proteomics'='processed_file',
          'mass_spectra_metabolomics'='mass_spectra_file',
          'preprocessed_file_metabolomics'='preprocessed_file',
          'processed_file_metabolomics'='processed_file',
          'harmonized_file_metabolomics'='harmonized_file');
        id_cols <- c('aligned_dna_short_read'='aligned_dna_short_read_id',
          'called_variants_dna_short_read'='aligned_dna_short_read_set_id',
          'aligned_rna_short_read'='aligned_rna_short_read_id',
          'outrider_rna_short_read'='outrider_rna_short_read_id',
          'readcounts_rna_short_read'='aligned_rna_short_read_set_id',
          'aligned_nanopore'='aligned_nanopore_id',
          'called_variants_nanopore'='aligned_nanopore_set_id',
          'aligned_pac_bio'='aligned_pac_bio_id',
          'called_variants_pac_bio'='aligned_pac_bio_set_id',
          'aligned_atac_short_read'='aligned_atac_short_read_id',
          'called_peaks_atac_short_read'='aligned_atac_short_read_id',
          'molecule_file_optical_mapping'='molecule_file_optical_mapping_id',
          'aligned_molecules_optical_mapping'='aligned_molecules_optical_mapping_id',
          'called_variants_optical_mapping'='aligned_optical_mapping_set_id',
          'aligned_iclr'='aligned_iclr_id',
          'called_variants_iclr'='called_variants_iclr_id',
          'aligned_chiatac'='aligned_chiatac_id',
          'called_peaks_chiatac'='called_peaks_chiatac_id',
          'interaction_loops_chiatac'='interaction_loops_chiatac_id',
          'contact_map_chiatac'='contact_map_chiatac_id',
          'raw_olink_proteomics'='raw_olink_proteomics_id',
          'processed_olink_proteomics'='processed_olink_proteomics_id',
          'mass_spectra_metabolomics'='mass_spectra_metabolomics_id',
          'preprocessed_file_metabolomics'='preprocessed_file_metabolomics_id',
          'processed_file_metabolomics'='processed_file_metabolomics_id',
          'harmonized_file_metabolomics'='harmonized_file_metabolomics_id');
        md5_cols <- c('aligned_dna_short_read'='md5sum',
          'called_variants_dna_short_read'='md5sum',
          'aligned_rna_short_read'='md5sum',
          'outrider_rna_short_read'='md5sum',
          'readcounts_rna_short_read'='md5sum',
          'aligned_nanopore'='md5sum',
          'called_variants_nanopore'='md5sum',
          'aligned_pac_bio'='md5sum',
          'called_variants_pac_bio'='md5sum',
          'aligned_atac_short_read'='md5sum',
          'called_peaks_atac_short_read'='peaks_md5sum',
          'molecule_file_optical_mapping'='md5sum',
          'aligned_molecules_optical_mapping'='md5sum',
          'called_variants_optical_mapping'='md5sum',
          'aligned_iclr'='md5sum',
          'called_variants_iclr'='md5sum',
          'aligned_chiatac'='md5sum',
          'called_peaks_chiatac'='peaks_md5sum',
          'interaction_loops_chiatac'='interaction_loops_md5sum',
          'contact_map_chiatac'='contact_map_md5sum',
          'raw_olink_proteomics'='md5sum',
          'processed_olink_proteomics'='md5sum',
          'mass_spectra_metabolomics'='md5sum',
          'preprocessed_file_metabolomics'='md5sum',
          'processed_file_metabolomics'='md5sum',
          'harmonized_file_metabolomics'='md5sum');
        if ("~{table_name}" %in% names(file_cols)) {
          writeLines("true", "check_table.txt")
        } else {
          writeLines("false", "check_table.txt")
        }
        writeLines(file_cols["~{table_name}"], "file_column.txt")
        writeLines(id_cols["~{table_name}"], "id_column.txt")
        writeLines(md5_cols["~{table_name}"], "md5_column.txt")
        RSCRIPT
    >>>

    output {
        String file_column = read_string("file_column.txt")
        String id_column = read_string("id_column.txt")
        String md5_column = read_string("md5_column.txt")
        Boolean check_table = read_boolean("check_table.txt")
    }

    runtime {
        docker: "rocker/tidyverse:4"
    }
}


task check_md5 {
    input {
        File data_table
        String file_column
        String md5_column
        String id_column
        Boolean stop_on_fail
    }

    command <<<
        R << RSCRIPT
        library(tidyverse)
        md5 <- function(f) {
            chk <- AnVIL::gsutil_stat(f) %>%
                select(contains("md5")) %>%
                unlist()
            if (is.null(chk)) chk <- ""
            writeLines(chk, "md5_b64.txt")
            system("python3 -c \"import base64; import binascii; print(binascii.hexlify(base64.urlsafe_b64decode(open('md5_b64.txt').read())))\" | cut -d \"'\" -f 2 > md5_hex.txt")
            hex <- readLines("md5_hex.txt")
            file.remove(c("md5_hex.txt", "md5_b64.txt"))
            return(hex)
        }
        tbl <- read_tsv("~{data_table}") %>%
            select(~{id_column}, ~{file_column}, ~{md5_column}) %>%
            rowwise() %>%
            mutate(md5_metadata = md5(~{file_column}))
        tbl <- tbl %>%
            mutate(status = ifelse(md5_metadata == "", "UNVERIFIED",
                                 ifelse(md5_metadata == ~{md5_column}, "PASS", "FAIL")))
        write_tsv(tbl, "md5_check.txt")
        status <- if (all(tbl[["status"]] == "PASS")) "PASS" else "FAIL"
        writeLines(status, "status.txt")
        if (as.logical(toupper('~{stop_on_fail}')) & status == 'FAIL') {
            stop('md5 check failed; see md5_check.txt for details')
        }
        RSCRIPT
    >>>

    output {
        File md5_check = "md5_check.txt"
        String md5_check_status = read_string("status.txt")
    }

    runtime {
        docker: "us.gcr.io/broad-dsp-gcr-public/anvil-rstudio-bioconductor:3.17.0"
    }
}

