#!/usr/bin/env bash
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

# Sets or deletes the Actions policy called NAME of the repository FULL_NAME. The policy is found by
# its name, so running this again changes nothing.
#
#   policy.sh set       creates or updates it from POLICY, the body the API takes
#   policy.sh delete    deletes it; fine if it, or the repository, does not exist

set -euo pipefail

policies="repos/${FULL_NAME}/actions/policies"

is_gone() {
  local answer
  ! answer="$(gh api "repos/${FULL_NAME}" --silent 2>&1)" && [[ "${answer}" == *"HTTP 404"* ]]
}

# Every step names its failure: bash ignores "set -e" in a function whose result is tested.
apply() {
  local ids id
  # Without the parents: a policy of an organization can have the same name and is not ours.
  # jq reads the name from the environment, so no character in it needs quoting.
  if ! ids="$(gh api --paginate "${policies}?has_parents=false" --jq '.policies[] | select(.name == env.NAME) | .id' 2>&1)"; then
    # A 404 can also mean that the token may not see policies. Then the repository still answers.
    if [[ "$1" == delete && "${ids}" == *"HTTP 404"* ]] && is_gone; then
      return 0
    fi
    echo "${ids}" >&2
    return 1
  fi
  id="${ids%%$'\n'*}"
  if [[ "$1" == set && -n "${id}" ]]; then
    gh api --method PUT "${policies}/${id}" --input - --silent <<<"${POLICY}" || return 1
  elif [[ "$1" == set ]]; then
    gh api --method POST "${policies}" --input - --silent <<<"${POLICY}" || return 1
  elif [[ -n "${id}" ]]; then
    gh api --method DELETE "${policies}/${id}" --silent || return 1
  fi
}

if [[ "${1:-}" != set && "${1:-}" != delete ]]; then
  echo "usage: policy.sh set|delete" >&2
  exit 2
fi

# Retried: with parallel calls GitHub now and then answers with an empty error body. Each try looks
# the policy up again, so one that was created in spite of the error is not created twice.
for _ in 1 2 3; do
  apply "$1" && exit 0
  sleep 5
done
exit 1
