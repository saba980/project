# Automated Zero-Downtime Immutable Infrastructure on AWS (Blue-Green)

This repo is a ready-to-run demo of an immutable, blue/green deployment pipeline using **Packer**, **Terraform**, **Jenkins**, and **AWS**.

## What it does
- Builds an **AMI** with Nginx and a static page using Packer.
- Provisions an **ALB** + two **Auto Scaling Groups** (BLUE and GREEN).
- Jenkins pipeline:
  1) Build AMI
  2) Scale GREEN up
  3) Health-check GREEN
  4) Switch ALB to GREEN
  5) Scale BLUE down

## Prereqs
- AWS account with permissions for EC2, ELBv2, Auto Scaling, IAM.
- Installed on Jenkins agent: `awscli`, `terraform >= 1.5`, `packer >= 1.9`, `jq`.
- VPC and two public subnets (use default VPC to start).

## Quick start
1. Update `terraform/terraform.tfvars.example` with your `vpc_id` and two `public_subnet_ids`.
2. Create a Jenkins Multibranch or Pipeline job pointing at this repo.
3. Run the pipeline. On success, the **ALB DNS** output will serve the demo page.

## Rollback
- Re-apply Terraform with `active_color=blue` and scale the BLUE ASG to 1.
