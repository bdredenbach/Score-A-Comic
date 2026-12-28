# Rebuild Score-A-Comic

This static site procedure uses the [December 28, 2026 snapshot](https://github.com/bdredenbach/Score-A-Comic/tree/66f7dc017f9c9f17d82615b7e142834a2cff474a) of `2.026-08-12-J`. The original source commit is `66f7dc017f9c9f17d82615b7e142834a2cff474a`. The recovery branch keeps that commit as its parent. The script checks the committed tree and required files, then exports that exact revision when requested. It ignores local source edits.

## Recover on a new machine

Use a full Git clone, Bash and tar on Linux or WSL. Use a new path for each build. Install the matching tools in the same environment as the shell.

Python 3.10 or newer and a current browser. The tracked static site needs no package installation.

```bash
git clone --branch recovery/rebuild-20261228 https://github.com/bdredenbach/Score-A-Comic.git
cd Score-A-Comic
bash rebuild.sh check
bash rebuild.sh build ../Score-A-Comic-restored
```

The check is read-only. The build creates a new source export and leaves it for inspection, including after a failure. It never replaces an existing directory. A passing source check only establishes Git object integrity and required file presence. Check the actual result of a new build before treating the snapshot as tested.

## Verify the result

The new directory is ready to serve at its root. Open http://127.0.0.1:8000/ after starting the printed preview command. Test a reload and offline mode. The check covers local HTML references and the presence of sw.js. Test a sample book in a fresh browser profile. The generation features need the user’s own provider credentials. Previously saved audio, issues and preferences live outside Git.

## Keep an independent copy

From the full clone, create a new bundle outside the repository and verify it. Store it on an independent protected drive. Git bundles omit untracked files, service data, LFS object content and release attachments. Keep those separately if needed.

```bash
git bundle create ../Score-A-Comic-20261228.bundle --branches --tags --remotes
git bundle verify ../Score-A-Comic-20261228.bundle
```

The recovery revision is fixed. After new work, back up the updated branches and repeat the clean build against a newly reviewed revision.
