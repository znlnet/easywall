#!/usr/bin/env bash
set -euo pipefail

repo=znlnet/easywall
upstream=jp1337/easywall
[[ $GITHUB_REPOSITORY == "$repo" && $GITHUB_REF == refs/heads/main ]]
tag=$(gh api "repos/$upstream/releases/latest" --jq .tag_name)
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
base=$(cat .github/upstream-revision)
[[ $base =~ ^[0-9a-f]{40}$ ]] || exit 1
git fetch --no-tags "https://github.com/$upstream.git" "refs/tags/$tag"
target=$(git rev-parse 'FETCH_HEAD^{commit}')
git merge-base --is-ancestor "$base" "$target" || {
    echo "::error::Upstream history diverged from the recorded revision."
    exit 1
}
version=$(dpkg-parsechangelog --show-field Version)

# A promotion may have succeeded just before a network or packaging failure.
# Also handles a conflict PR resolved and merged by a maintainer.
if [[ $base == "$target" ]]; then
    [[ v$version == "$tag" ]]
    published=$(gh api "repos/$repo/releases/latest" --jq .tag_name)
    if [[ $published != "$tag" ]]; then
        active=$(gh api "repos/$repo/actions/workflows/release.yml/runs?per_page=30" \
            --jq '[.workflow_runs[] | select(.status != "completed")] | length')
        if [[ $active == 0 ]]; then
            gh workflow run release.yml --repo "$repo" --ref main
        fi
    fi
    echo "Already synced to $tag"
    exit 0
fi
dpkg --compare-versions "${tag#v}" gt "$version"

git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'

# The fork has independent history. Use the last imported upstream tree as
# the common ancestor, keeping the fork's workflows and append-only journal.
# GITHUB_TOKEN cannot push edits to workflow definitions.
git read-tree "$target"
git restore --staged --source="$base" -- .github/workflows
incoming=$(git commit-tree "$(git write-tree)" -p "$base" -m "Import $tag")
status=0
merge=$(git merge-tree --write-tree --name-only --merge-base="$base" HEAD "$incoming") || status=$?
(( status <= 1 )) || exit "$status"
tree=${merge%%$'\n'*}
git read-tree "$tree"
git restore --staged --source=HEAD -- context.md
printf '%s\n' "$target" > .github/upstream-revision
git add .github/upstream-revision

# Never run upstream code in this job with a write token. Read staged blobs.
if [[ $(git show :debian/changelog | sed -n '1s/^easywall (\([^)]*\)).*/v\1/p') != "$tag" ]] ||
   ! git show :internal/shared/version.go | grep -Fx "var CurrentVersion = \"${tag#v}\"" ||
   ! git show :internal/shared/version.go | grep -F "api.github.com/repos/$repo/releases/latest" ||
   ! git show :locales/status.json | jq -e '.zh.reviewed == true' ||
   ! git show :locales/zh.json | jq -e 'length > 0' ||
   ! git diff --cached --quiet HEAD -- install.sh scripts/sync-upstream.sh; then
    status=1
fi
files=$(git diff --cached --name-only -z HEAD | jq -Rrs 'split("\u0000") | map(select(length > 0) | "`" + . + "`") | join(", ")')
cat >> context.md <<EOF

### $(TZ=Asia/Shanghai date '+%Y-%m-%d %H:%M:%S')
- **修改原因**：同步上游正式版 $tag。
- **涉及文件**：[$files]
- **具体变更**：将 $upstream 的版本 $tag（$target）与本仓库定制合并，保留本仓库的工作流配置。
EOF
git add context.md
git commit -m "chore: sync $upstream $tag"
candidate=$(git rev-parse HEAD)

if (( status == 1 )); then
    printf '%s\n' "$merge"
    branch="review/upstream-$tag"
    remote=$(git ls-remote --heads origin "refs/heads/$branch")
    if [[ -z $remote ]]; then
        git push origin "HEAD:refs/heads/$branch"
    fi
    existing=$(gh pr list --repo "$repo" --base main --head "$branch" --json number --jq '.[].number')
    if [[ -z $existing ]]; then
        echo "https://github.com/$repo/compare/main...$branch?expand=1" >> "$GITHUB_STEP_SUMMARY"
        gh pr create --repo "$repo" --draft --base main --head "$branch" \
            --title "Resolve upstream $tag conflicts" --body-file - <<EOF
> [!WARNING]
> AI-generated

同步 [$upstream $tag](https://github.com/$upstream/releases/tag/$tag) 时出现冲突或定制检查失败。自动发布已暂停。请解决冲突并核对简体中文、验证器名称、更新来源及安装脚本，待检查通过后再合并。
EOF
    fi
    echo "::error::Review required for $tag"
    exit 1
fi

# A push using GITHUB_TOKEN does not start push workflows. Explicitly dispatch
# each check on an isolated branch, then fast-forward main to that same SHA.
branch="sync/$tag-$GITHUB_RUN_ID-$GITHUB_RUN_ATTEMPT"
git push origin "HEAD:refs/heads/$branch"
trap 'git push origin --delete "$branch" || true' EXIT
for workflow in build test security; do
    gh workflow run "$workflow.yml" --repo "$repo" --ref "$branch"
done

for _ in $(seq 1 90); do
    runs=$(gh api "repos/$repo/actions/runs?head_sha=$candidate&event=workflow_dispatch&per_page=100" |
        jq --arg branch "$branch" '[.workflow_runs[] | select(.head_branch == $branch)
            | select(.name == "Build" or .name == "Test" or .name == "Security")]')
    if jq -e 'any(.[]; .status == "completed" and .conclusion != "success")' <<<"$runs"; then
        jq -r '.[] | [.name, .html_url, .conclusion] | @tsv' <<<"$runs"
        exit 1
    fi
    if jq -e '([.[].name] | unique) == ["Build","Security","Test"] and all(.[]; .conclusion == "success")' <<<"$runs"; then
        git push origin "$candidate:refs/heads/main"
        gh workflow run release.yml --repo "$repo" --ref main
        exit 0
    fi
    sleep 30
done
echo "::error::Timed out waiting for checks on $candidate"
exit 1
