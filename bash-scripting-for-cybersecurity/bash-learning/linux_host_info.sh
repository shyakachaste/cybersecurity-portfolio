#!/bin/bash

# Linux Host Information Collector

current_username="$(whoami)"
hostname="$(hostname)"
os_name="$(uname -s)"
kernel_version="$(uname -r)"
uptime="$(uptime -p)"
date="$(date)"
wrk_dir="$(pwd)"

echo "============================================================"
echo "          LINUX HOST INFORMATION COLLECTOR"
echo "============================================================"
echo ""
echo "                     USER INFORMATION                       "
echo "------------------------------------------------------------"
read -p "Enter Your Full Name: " user_full_name
read -p "Enter Your Department Name: " department
read -p "Asset ID: " asset_id
echo ""
echo "                     SYSTEM INFORMATION                     "
echo "------------------------------------------------------------"
echo "Current Username: ${current_username}"
echo "Hostname: ${hostname}"
echo "Operating System: ${os_name}"
echo "Kernel Version: ${kernel_version}"
echo "Uptime: ${uptime}"
echo "Date and Time: ${date}"
echo "Working Directory: ${wrk_dir}"
echo ""
