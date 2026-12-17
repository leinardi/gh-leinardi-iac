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

# import blocks for resources created outside OpenTofu (by hand, or by GitHub itself, such as the
# github-pages environment Pages creates), one comment each saying why. Delete a block once its
# import has been applied: an import is skipped while its address is in the state.

# One-off import: gotilert's release environment was created by GitHub on the first release.yaml
# run, with no deployment branch policy: OpenTofu creates the "main" policy.
#
# Delete this block once the import has been applied.

import {
  to = module.repo_gotilert.module.environments.github_repository_environment.this["release"]
  id = "gotilert:release"
}

# One-off import: cautes' github-pages environment and its "main" branch policy (id 71426618) were
# created by GitHub when Pages was enabled.
#
# Delete these blocks once the import has been applied.

import {
  to = module.repo_cautes.module.environments.github_repository_environment.this["github-pages"]
  id = "cautes:github-pages"
}

import {
  to = module.repo_cautes.module.environments.github_repository_environment_deployment_policy.this["github-pages/branch/main"]
  id = "cautes:github-pages:71426618"
}
