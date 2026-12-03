#!/bin/bash
#---------------------------------------------------#
# GENOMICS PROJECT: OrthoFinder
#---------------------------------------------------#
# group_2_orthofinder.sh
# Authors:
#   - Enkhdul Batkhuyag
#   - Ciara Briones
#   - Nomthandanzo
#   - Jason Looney
#   - Amber Wright
# Version 1.0 Nov 2026
#---------------------------------------------------#
# Purpose : Infer orthogroups across all species using OrthoFinder.
# Requires: group_2_genomics_project.sh must be run FIRST. It creates the protein
#           files (one per species, renamed, longest isoform only, stop codons trimmed).
# Input   : analysis/orthofinder/<CODE>_new_ids_protein.faa
# Output  : analysis/orthofinder/OrthoFinder/Results_<date>/   (full OrthoFinder output)
#           output_data/orthofinder_results/                   (key files we report)
#---------------------------------------------------#

# Directory structure (same as the main script)
WORKDIR="Mammals_Group_2"
ANALYSISDIR="analysis"
# Go to Mammals_Group_2 working directory
#cd $WORKDIR

# Run OrthoFinder on the protein files made in group_2_genomics_project.sh
# Input: analysis/orthofinder/ (one protein .faa file per species, renamed, longest isoform only)
# "-f" is the folder of FASTA files, one per species
# Results are written inside analysis/orthofinder/OrthoFinder/
orthofinder -f ${ANALYSISDIR}/orthofinder/
