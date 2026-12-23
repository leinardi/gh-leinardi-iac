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

locals {
  policy = {
    name        = var.name
    target      = "actions"
    enforcement = "active"
    conditions = {
      workflow_path = {
        include = var.workflow_paths
        exclude = []
      }
    }
    rules = [
      {
        type       = "restrict_action_events"
        parameters = { allowed_events = var.allowed_events }
      }
    ]
  }
}

# An Actions policy, set through the REST API because the provider has no resource for it yet.
#
# The script runs when the resource is created and when it is destroyed. A changed value replaces the
# resource: the old policy is deleted and the new one created. It does not detect a change made in the
# GitHub UI; `tofu apply -replace` on this resource re-applies the wanted state. gh authenticates as
# the provider does locally (gh auth login, or GITHUB_TOKEN).
#
# OpenTofu runs a destroy provisioner only while its block is still in the configuration. To remove
# the policy of a repository whose whole module block goes away, empty its list and apply first.
resource "terraform_data" "policy" {
  # A destroy provisioner can only read the resource itself.
  input = {
    full_name = var.full_name
    name      = var.name
  }

  triggers_replace = {
    full_name = var.full_name
    policy    = jsonencode(local.policy)
  }

  provisioner "local-exec" {
    command = "${path.module}/policy.sh set"
    environment = {
      FULL_NAME = var.full_name
      NAME      = var.name
      POLICY    = jsonencode(local.policy)
    }
  }

  provisioner "local-exec" {
    when    = destroy
    command = "${path.module}/policy.sh delete"
    environment = {
      FULL_NAME = self.input.full_name
      NAME      = self.input.name
    }
  }
}
