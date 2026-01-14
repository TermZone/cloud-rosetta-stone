# ☁️ Cloud Rosetta Stone

![Terraform Version](https://img.shields.io/badge/Terraform-1.5+-blueviolet?logo=terraform)
![License](https://img.shields.io/badge/License-MIT-green)
![Cloud](https://img.shields.io/badge/Cloud-AWS%20|%20Alibaba%20|%20Azure-blue)

This project creates a **Cloud Rosetta Stone** — a technical reference mapping equivalent services across major cloud providers with a focus on **Infrastructure as Code (Terraform)**.

Drawing from my experience as a **Cloud Support Engineer (Junior DevOps) at Alibaba Cloud**, I built this to help teams navigate the terminology and resource differences when migrating or managing multi-cloud environments.

---

## 📂 Project Structure

- **`/aws-infra`**: Production-ready VPC and S3 configurations using AWS Provider v5.x.
- **`/alibaba-infra`**: Equivalent VPC and OSS configurations using Aliyun Provider v1.220+.
-- **`/azure-infra`**: Equivalent VPC and Blob stoag configurations (unimplemented)
- **`README.md`**: The master service mapping guide.

---

## 🌐 Core Networking & Storage Mapping

| Service Category | Alibaba Cloud | AWS | Azure |
|------------------|---------------|-----|-------|
| **VPC** | `alicloud_vpc` | `aws_vpc` | `azurerm_virtual_network` |
| **Subnet** | `alicloud_vswitch` | `aws_subnet` | `azurerm_subnet` |
| **Object Storage** | `alicloud_oss_bucket` | `aws_s3_bucket` | `azurerm_storage_container` |
| **Zones** | `alicloud_zones` (data) | `aws_availability_zones` | `azurerm_availability_zones` |

---

## 🔐 Security Standards (Object Storage)

This project enforces the "Private by Default" standard across all providers using standalone resources to avoid deprecation warnings.

| Security Feature | AWS Implementation | Alibaba Cloud Implementation |
|-----------------|--------------------|------------------------------|
| **ACL Management** | `aws_s3_bucket_acl` | `alicloud_oss_bucket_acl` |
| **Ownership** | `aws_s3_bucket_ownership_controls` | Managed via RAM / Bucket Policies |
| **Public Block** | `aws_s3_bucket_public_access_block` | `alicloud_oss_bucket_public_access_block` |

---

## 🚧 Roadmap
- [ ] Add Google Cloud Platform (GCP) modules.
- [ ] Map Auto-scaling Groups (ESS vs. ASG).
- [ ] Add GitHub Actions for automated `terraform validate`.

---

## 🤝 Contributions
Feel free to open a PR if you'd like to contribute mappings for GCP, Oracle, or more complex services like Kubernetes (ACK vs. EKS).