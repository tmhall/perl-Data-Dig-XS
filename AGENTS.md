# AGENTS.md

Data::Dig::XS: the walk of Data::Dig in XS, an optional speed-up. Released on
CPAN as `Data-Dig-XS`; the repository is `tmhall/perl-Data-Dig-XS`. The code is
`XS.xs`, which `lib/Data/Dig/XS.pm` loads. The design is
tmhall/perl-Data-Dig#76, and the walk is #2.

## Build, tests and lint

```
perl Makefile.PL && make
prove -br t
prove -b -I../perl-Data-Dig/lib -r xt
tools/tidy-check
tools/critic-check
```

CI runs all of these, and also checks that the branch and each commit name an
issue (`issue-<n>-<name>`, `Issue #<n> ...`), and that no such issue has
shipped in an earlier release: more work on one that has goes in a new issue.
`xt` needs Test::CodeAudit, CPAN::Changes and Data::Dig 0.030 or later, from
CPAN or from `lib` in a clone of `tmhall/perl-Data-Dig`, as above. The lint
versions are pinned: install them with
`cpanm Perl::Tidy@$(tools/tidy-check --version) $(tools/critic-check --pins)`.
CI tests every stable Perl from 5.8 to the latest on each push, a threaded one,
old and new, and the latest Strawberry Perl on Windows. Each also runs
Data::Dig's own `t` on this build, from the commit pinned in
`.github/workflows/tests.yml`, and fails on a compiler warning about `XS.xs`.
`xt` runs on the latest on Linux only, with `AUTHOR_TESTING=1`, which makes a
missing module fail rather than skip. A test run that passes but writes to
stderr fails CI. CI also runs `make distcheck` and `make disttest`.

## Don't edit by hand

- `ppport.h`, written by Devel::PPPort:
  `perl -MDevel::PPPort -e 'Devel::PPPort::WriteFile("ppport.h")'`.

## Pitfalls

- **Tests run on the build, with `prove -b`.** `prove -l` can't find the
  compiled code. Run `make` again after a change to `XS.xs` or `XS.pm`.
- **After a change to `$VERSION`, run `perl Makefile.PL && make`.** `make`
  alone keeps the old version in the compiled code, which then refuses to
  load.
- **One Perl per build.** Before building with another Perl, run
  `make distclean`.
- **Perl 5.8.1 and up**, in C too. `perl ppport.h --compat-version=5.8.1 XS.xs`
  names what `XS.xs` uses that older Perls lack. In Perl, no `//`, `say` or
  `use parent`. `Makefile.PL` gives MakeMaker before 6.68 meta-spec 1.4, since
  meta-spec 2 drops every prerequisite from its MYMETA; keep it.
- **`xt/self-audit.t`** requires `use strict`, `use warnings` and a
  `tests => N` plan (no `done_testing`) in every test file, and fails a test
  that calls a `Data::Dig::XS::_` sub.
- **`xt/random-walks.t`** compares random walks with and without this module. A
  failure prints its seed: `prove -b -I../perl-Data-Dig/lib xt/random-walks.t ::
  SEED` takes the same walks again, on the same Perl. After a change to `XS.xs`,
  run it on an old Perl too. The walks are made in `t/lib/Local/RandomWalk.pm`,
  which says what may differ.
- **`Changes`**: each pull request adds lines under the one `Not Released`
  entry, whose version is `$VERSION`, under a category heading. The first
  pull request after a release bumps `$VERSION` and opens that entry. Before
  the first `v*` tag, each pull request instead bumps `$VERSION` by 0.001 and
  adds an entry dated the day it merges, in UTC. `xt/changes.t` checks the
  version and the headings.
- **`MANIFEST` is kept by hand.** A new file goes in `MANIFEST` or
  `MANIFEST.SKIP`, or the `distcheck` step fails.
