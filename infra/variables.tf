variable "zone" {
  description = "Default UpCloud zone for resources"
  type        = string
  default     = "fi-hel1"
}

variable "compute_plan" {
  description = "Default UpCloud plan for compute instances"
  type        = string
  default     = "STARTER-1xCPU-1GB" # UpCloud limitation is 5 starter plan instances per account. If you need more, cheapest option is "PREMIUM-1xCPU-1GB".
}

variable "compute_os" {
  description = "Default operating system template for compute instances"
  type        = string
  default     = "Debian GNU/Linux 13 (Trixie)"
}

variable "ssh_public_keys" {
  description = "SSH public keys for server access"
  type        = list(string)
}