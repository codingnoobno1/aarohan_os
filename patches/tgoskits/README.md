# StarryOS patch queue

Numbered patches (`0001-….patch`) that `scripts/tgoskits.sh prepare` applies, in order, on top of
the commit pinned by `third_party/tgoskits`. The queue is empty: StarryOS is used unmodified.

To add or change a patch:

```sh
scripts/tgoskits.sh prepare          # creates build/tgoskits
cd build/tgoskits                    # edit, then git commit (one commit per patch)
cd ../.. && scripts/tgoskits.sh export
git add patches/tgoskits
```

Keep the queue small. Each patch should say in its commit message why it is needed and link the
upstream pull request once there is one. Drop it when a pin bump includes the change.
