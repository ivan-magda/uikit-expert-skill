# Releasing UIKit Expert

Use `vX.Y.Z` tags. Keep the root marketplace version, its plugin entry, the Claude manifest and `packaging/tessl-plugin.json` in sync without the v prefix. Pushing a v-tag triggers Tessl publication. Do this only for an approved release.

## Before merging

Run these checks from the repository root.

```sh
claude plugin validate --strict .
claude plugin validate --strict ./plugin
claude plugin validate --profile directory ./plugin
npx skills add . --list
sh tests/check-install.sh
```

To test an existing manual link, create it against the root `uikit-expert/` folder in a disposable checkout of v1.4.0. Update that checkout to the candidate without changing the link. Run `sh tests/check-install.sh /path/to/the/link` from the updated checkout. Repeat with the skill directory installed by each package manager. A link can resolve to a directory that has no skill, as it did in 1.4.1 and 1.4.2.

Test global upgrades from both 1.4.0 and 1.4.2. Skills CLI 1.11.0 can fail to follow the legacy symlink during a global update from 1.4.0. Verify the one-time reinstall in [Troubleshooting](README.md#troubleshooting), then run `npx skills update -g --source ivan-magda/uikit-expert-skill` again. Include the reinstall instructions in the release notes.

The Directory bundle contains no images. Keep the artwork in `assets/` outside the bundle. Expect the `ICON_MISSING` advisory in the Directory profile. Resolve any other finding before release.

In a clean project, install from the PR branch with `npx skills add https://github.com/ivan-magda/uikit-expert-skill/tree/<branch>` and try each skill by name. For upgrades, keep a second project on the prior version. After merging, run `npx skills update -p --source ivan-magda/uikit-expert-skill` there and check the paths and commit in `skills-lock.json`.

Test the Tessl package from the repository root without publishing. The tag workflow assembles the same files in a temporary directory.

```sh
stage=$(mktemp -d)
cp -R plugin/skills/uikit-expert/. "$stage/"
mkdir "$stage/.tessl-plugin"
cp packaging/tessl-plugin.json "$stage/.tessl-plugin/plugin.json"
tessl plugin lint "$stage"
tessl plugin pack "$stage" --output "$stage.tgz"
```

Run `claude plugin marketplace update uikit-expert-skill` and `claude plugin update uikit-expert@uikit-expert-skill` on a previous install after merge. Confirm the new version and exactly one skill with `claude plugin details uikit-expert@uikit-expert-skill`.

## Publishing

Before future merges, check the tracked branch and Auto-publish setting. Once listed, a passing update on the tracked branch can go live before you tag a GitHub release.

Validate the PR branch in Claude Directory with plugin path `plugin`. After merge, compare the reviewed tree with `main` and inspect any differences. Validate `main` again and confirm the portal shows its current SHA. Increment the plugin version for each release and keep its marketplace entry in sync. Check existing tags and GitHub Releases before tagging. Publish a GitHub Release from the verified tag with upgrade notes. Submit the first version for review as a separate step. Track the security scan and policy decision in Versions.
