# MIT License
#
# Copyright (c) 2026 Roberto Leinardi
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

variable "full_name" {
  type        = string
  description = "GitHub repository with its owner, e.g. \"leinardi/gh-leinardi-iac\""
}

variable "name" {
  type        = string
  default     = "Allow pull_request_target for the review workflows"
  description = "Name of the policy. It is how the policy is found again, so a policy made by hand with this name is taken over."
}

variable "workflow_paths" {
  type        = list(string)
  description = "The workflow files the policy covers, e.g. \".github/workflows/ai-review.yaml\". Every other workflow keeps GitHub's default."
}

variable "allowed_events" {
  type        = list(string)
  default     = ["pull_request", "pull_request_target", "issue_comment"]
  description = "The events that may start these workflows."
}
