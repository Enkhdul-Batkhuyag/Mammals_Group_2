#!/bin/bash
#---------------------------------------------------#
# Selection Analysis Script
# Authors:
#   - Enkhdul Batkhuyag
#   - Ciara Briones
#   - Nomthandanzo
#   - Jason Looney
#   - Amber Wright
# Version 1.0 Nov 2026
#---------------------------------------------------#

#Define variables
WORKDIR=/btec_640/genomics_project/Mammals_Group_2
ALIGNDIR= ${WORKDIR}/analysis/selection_analysis/input_data 
OUTDIR= ${WORKDIR}/analysis/selection_analysis/busted_results #where JSON file will be saved


mkdir -p ${OUTDIR}

