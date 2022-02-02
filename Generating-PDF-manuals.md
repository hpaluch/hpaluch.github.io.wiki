Here are ad-hoc guides how to generate PDF versions of open source manuals

## Building Debian Packages with git-buildpackage

Official docs are HTML only (including public pages):
- online: https://honk.sigxcpu.org/projects/git-buildpackage/manual-html/ (referenced from: https://wiki.debian.org/PackagingWithGit?action=print)
- as part of Debian 10 package `git-buildpackage`: `/usr/share/doc/git-buildpackage/manual-html/`

I used these commands to build PDF version on `Debian 10`:

```bash
sudo apt-get install python-setuptools xsltproc gtk-doc-tools docbook-to-man dblatex

mkdir -p ~/src
cd ~/src
apt-get source git-buildpackage
cd git-buildpackage-0.9.14/docs
mkdir output
cd output
gtkdoc-mkpdf module1 ../manual.xml
```
There should be created new PDF file called `module1.pdf`

Used docs:
- https://developer.gnome.org/gtk-doc-manual/stable/plain_makefiles.html.en

## [Jenkins Job Builder](https://jenkins-job-builder.readthedocs.io/en/latest/index.html)

Generates Jenkins Job from YAML template.

- Online docs: https://jenkins-job-builder.readthedocs.io/en/latest/index.html
- Git repo: https://opendev.org/jjb/jenkins-job-builder

This one is living nightmare - tested on Debian 10...

```bash
sudo apt-get install git make python-sphinx python-pip \
     python-yaml python-pbr python-stevedore python-fasteners \
     python-sphinxcontrib.programoutput latexmk \
     texlive-latex-recommended texlive-fonts-recommended \
     texlive-latex-extra     
sudo pip install  jenkins-job-builder

mkdir -p ~/projects
cd ~/projects
git clone https://opendev.org/jjb/jenkins-job-builder.git
cd jenkins-job-builder
python setup.py build
sudo python setup.py install
cd doc
# but see text below...
make latexpdf
```
Errors and workarounds:

Reference warnings treated as errors. Workaround is to disable
treating warnings as errors (remove `-W` option) - with this change in `doc/Makefile`:

```diff
diff -u Makefile{.orig,}
--- Makefile.orig	2020-12-07 11:07:20.405219969 +0000
+++ Makefile	2020-12-07 11:07:50.009080074 +0000
@@ -2,7 +2,7 @@
 #
 
 # You can set these variables from the command line.
-SPHINXOPTS    = -W
+#SPHINXOPTS    = -W
 SPHINXBUILD   = sphinx-build
 PAPER         =
 BUILDDIR      = build
```
  
LaTeX reports `LaTeX Error: Too deeply nested.` fatal error.
To resolve this issue:

- copy original LaTeX format file to your HOME (must be in home!):

  ```bash
  cp /usr/share/texlive/texmf-dist/tex/latex/base/latex.ltx ~/
  ```
- And make this change to `~/latex.ltx`

  ```diff
  diff -u /usr/share/texlive/texmf-dist/tex/latex/base/latex.ltx ~/latex.ltx
  --- /usr/share/texlive/texmf-dist/tex/latex/base/latex.ltx	2018-12-11 22:32:49.000000000 +0000
  +++ /home/ansible/latex.ltx	2020-12-07 14:31:35.162900923 +0000
  @@ -4698,7 +4698,7 @@
   \newif\if@noitemarg \@noitemargfalse
   \newif\if@nmbrlist  \@nmbrlistfalse
   \def\list#1#2{%
  -  \ifnum \@listdepth >5\relax
  +  \ifnum \@listdepth >50\relax
       \@toodeep
     \else
       \global\advance\@listdepth\@ne
  @@ -4899,7 +4899,7 @@
   \let\endenumerate =\endlist
   \newcount\@itemdepth \@itemdepth = 0
   \def\itemize{%
  -  \ifnum \@itemdepth >\thr@@\@toodeep\else
  +  \ifnum \@itemdepth >50\@toodeep\else
       \advance\@itemdepth\@ne
       \edef\@itemitem{labelitem\romannumeral\the\@itemdepth}%
       \expandafter
  ```
- now rebuild all TeX formats:
  
  ```bash
  rm -rf ~/.texlive2018/
  fmtutil-user --all
  ```
- clean build directory and run LaTeX again:

  ```bash
  cd ~/projects/jenkins-job-builder/doc
  make clean latexpdf
  ```


## [OpenNebula](http://docs.opennebula.org/)

GitHub docs are on:
- https://github.com/OpenNebula/docs

Tested on Debian 10 as of 2020-12-19:

> NOTE: We MUST use Python3 version of Sphinx, because
> Python2 version does not handle new Unicode extensions
> (emojis and other dumb stuff).

Prepare environment using:

```shell
sudo apt-get install git make python3-sphinx-rtd-theme \
     python3-yaml python3-dev python3-pip 
sudo pip3 install sphinx-prompt

mkdir ~/projects
cd ~/projects
git clone https://github.com/OpenNebula/docs.git
cd docs/

# I used exaclty this version of Docs:
git describe --long --always --dirty
# 8916f2ce
```

Try HTML version first:

```shell
# should proceed without error:
make html
```

Install required (PDF)LaTex packages:

```shell
sudo apt-get install latexmk texlive-latex-recommended \
  texlive-fonts-recommended texlive-latex-extra
```

Now try (PDF)LaTeX version:

```shell
make latexpdf
```

Ooopsss:
```
! Package inputenc Error: Unicode character ​ (U+200B)
(inputenc)                not set up for use with LaTeX.

See the inputenc package documentation for explanation.
Type  H <return>  for immediate help.
 ...

l.8695 ...also override these SPICE parameters ​

X
```

Apply this patch:
```diff
diff --git a/source/deployment/open_cloud_host_setup/kvm_driver.rst b/source/deployment/open_cloud_host_setup/kvm_driver.rst
index 20b341a8..de49853f 100644
--- a/source/deployment/open_cloud_host_setup/kvm_driver.rst
+++ b/source/deployment/open_cloud_host_setup/kvm_driver.rst
@@ -158,7 +158,7 @@ OpenNebula automatically generates a number of CPU shares proportional to the CP
     ...
     |-- cpu.shares
     |-- cpu.stat
-    |-- machine-qemu\x2d1\x2done\x2d73.scope
+    |-- machine-qemu-1-one-73.scope
     |   |-- cgroup.clone_children
     |   |-- cgroup.event_control
     |   |-- cgroup.procs
@@ -167,7 +167,7 @@ OpenNebula automatically generates a number of CPU shares proportional to the CP
     |   `-- vcpu0
     |       |-- cgroup.clone_children
     |       ...
-    |-- machine-qemu\x2d2\x2done\x2d74.scope
+    |-- machine-qemu-2-one-74.scope
     |   |-- cgroup.clone_children
     |   |-- cgroup.event_control
     |   |-- cgroup.procs
@@ -183,9 +183,9 @@ with the CPU shares for each VM:
 
 .. prompt:: bash $ auto
 
-    $ cat '/sys/fs/cgroup/cpu,cpuacct/machine.slice/machine-qemu\x2d1\x2done\x2d73.scope/cpu.shares'
+    $ cat '/sys/fs/cgroup/cpu,cpuacct/machine.slice/machine-qemu-1-one-73.scope/cpu.shares'
     512
-    $ cat '/sys/fs/cgroup/cpu,cpuacct/machine.slice/machine-qemu\x2d2\x2done\x2d74.scope/cpu.shares'
+    $ cat '/sys/fs/cgroup/cpu,cpuacct/machine.slice/machine-qemu-2-one-74.scope/cpu.shares'
     1024
 
 .. note:: The cgroups (directory) layout can be different based on your operating system and configuration. The `libvirt documentation <https://libvirt.org/cgroups.html>`__ describes all the cases and a way the cgroups are managed by libvirt/KVM.
diff --git a/source/deployment/sunstone_setup/sunstone.rst b/source/deployment/sunstone_setup/sunstone.rst
index e013ffd6..71600d00 100644
--- a/source/deployment/sunstone_setup/sunstone.rst
+++ b/source/deployment/sunstone_setup/sunstone.rst
@@ -424,7 +424,7 @@ its console dialog that communicates with the proxy by using websockets.
 .. note:: For the correct functioning of the SPICE Web Client, we recommend defining by default
     some SPICE parameters in ``/etc/one/vmm_mad/vmm_exec_kvm.conf``. In this way, once modified the
     file and restarted OpenNebula, it will be applied to all the VMs instantiated from now on. You can
-    also override these SPICE parameters ​​in VM Template. For more info check :ref:`Driver Defaults
+    also override these SPICE parameters in VM Template. For more info check :ref:`Driver Defaults
     <kvmg_default_attributes>` section.
 
 .. _virt_viewer_sunstone:
diff --git a/source/operation/vm_management/vm_instances.rst b/source/operation/vm_management/vm_instances.rst
index 6e04d86b..19b88579 100644
--- a/source/operation/vm_management/vm_instances.rst
+++ b/source/operation/vm_management/vm_instances.rst
@@ -978,7 +978,7 @@ The command can also be set for each container, by updating the ``GRAPHICS`` sec
 
 .. note:: For the correct functioning of the SPICE Web Client, we recommend defining by default some SPICE parameters in ``/etc/one/vmm_mad/vmm_exec_kvm.conf``.
   In this way, once modified the file and restarted OpenNebula, it will be applied to all the VMs instantiated from now on.
-  You can also override these SPICE parameters ​​in VM Template. For more info check :ref:`Driver Defaults <kvmg_default_attributes>` section.
+  You can also override these SPICE parameters in VM Template. For more info check :ref:`Driver Defaults <kvmg_default_attributes>` section.
 
 .. warning:: It is advised for RPM distros to update the command since it doesn't work when running it through ``lxc exec``. For example, a valid command would be ``/bin/bash``. Keep in mind it grants a root shell inside the container.
```

Now the command `make latexpdf` should proceed without errors
and there should be PDf files under `build/latex/`.

## Printing manual pages to PDF

Tested on Debian10.

Install groff:

```shell
sudo apt-get install groff
```

Example printing `bash(1)` manual to PDF:

```shell
mkdir -p ~/manuals
cd ~/manuals
cp /usr/share/man/man1/bash.1.gz .
gzip -d bash.1.gz
groff -T pdf -man bash.1 > bash.1.pdf
# simple check
file bash.1.pdf
# output/bash.1.pdf: PDF document, version 1.4
```

## [Jekyll blog generator](https://jekyllrb.com/docs/posts/)

WARNING! This conversion is incomplete, but it is better than nothing.

Tested on Debian 10.

Install requirements:

```shell
sudo apt-get install pandoc texlive-xetex
```

NOTE: `xelatex` is required to process Unicode characters. Regular
LaTeX would bail out with error like:

```
! Package inputenc Error: Unicode character ├ (U+251C)
(inputenc)                not set up for use with LaTeX.
```
(Jekyll documents use Unicode frames in tree outputs).

Now checkout Jekyll documentation source (MarkDown files):

```shell
mkdir -p ~/projects
cd ~/projects
git clone --depth 1 https://github.com/jekyll/jekyll.git
cd jekyll
```

And generate PDF from files that you are interested, for
example:

```shell
pandoc --pdf-engine=xelatex -o ~/jekyll-unicode.pdf \
          -V 'mainfont:DejaVuSerif' \
          -V 'sansfont:DejaVuSans' \
          -V 'monofont:DejaVuSansMono' \
          -V 'mathfont:TeXGyreDejaVuMath-Regular' \
  pages.md posts.md front-matter.md collections.md \
  datafiles.md assets.md static_files.md
```

The `-V ...` arguments are grabbed from:

- https://tex.stackexchange.com/a/234796

They are necessary to avoid these warnings with default fonts:

```
[WARNING] Missing character: There is no ├ in font [lmmono10-regular]:!
```

Tips:

- Pandoc is written in Haskell (!) - if you are looking for
  real-world (and really big) example of using that language - see
  https://pandoc.org/installing.html#compiling-from-source how to
  obtain Haskell sources of Pandoc, or under Debian use standard
  command `apt-get source pandoc`.
  
## Fedora Koji manual

Koji is Fedora build system:
- https://docs.pagure.org/koji/

To build docs we have to convert single svg image to png.
You must have installed working Sphinx with full LaTeX and
ImageMagick for `convert` command.
In my example I did:

```bash
mkdir ~/projects
git clone --depth=1 https://pagure.io/koji.git
cd koji/docs
( cd source && convert koji_structure1.svg koji_structure1.png
```

Now replace picture name as shown in diff below:
```diff
 diff -u source/index.rst{.orig,}
--- source/index.rst.orig	2021-10-07 17:05:07.084369901 +0200
+++ source/index.rst	2021-10-07 16:58:33.593841015 +0200
@@ -88,7 +88,7 @@
 Koji Components
 ===============
 
-.. figure:: koji_structure1.svg
+.. figure:: koji_structure1.png
    :scale: 50 %
    :alt: Koji component structure diagram
```
Finally you can run build command:
```bash
make latexpdf
```
Above command should build PDF manual
as `build/latex/Koji.pdf`

## OpenEBS PDF manual

Official OpenEBS website is on:
- https://openebs.io/docs/

It uses Docusaurus to generate web pages.

I made this project to export OpenEBS website
to PDF using [Puppeteer](https://github.com/puppeteer/puppeteer):

- https://gitlab.com/hpaluch/openebs-to-pdf

## Again Using Puppeteer

Please also see:

- https://github.com/hpaluch/page-to-pdf

## Avocado

Additionally to Sphinx
install `XeLaTeX` to support Unicode characters:
```bash
sudo apt-get install texlive-xetex
```
And now:
```bash
git clone --depth=5 https://github.com/avocado-framework/avocado.git
cd avocado/docs/
make html # pilot build

# now PDF stuff
make latexpdf LATEXMKOPTS="-xelatex"
# if you get .svg image errors, remove them
# from source/quickstart/index.rst
```


## Apache AirFlow

Work in progress - tested under Ubuntu 20:
```bash
sudo apt-get install docker-compose
# ensure that you are in group 'docker' before continue
mkdir -p ~/projects
cd ~/projects
git clone -b 2-2-stable https://github.com/apache/airflow.git
cd airflow
# test: this will generate html docs for apache-airflow only:
./breeze build-docs -- --package-filter apache-airflow
# look into docs/_build
```

Try this hack to build EPUB instead:
```diff
diff -u docs/exts/docs_build/docs_builder.py{.xxxx,}
--- docs/exts/docs_build/docs_builder.py.xxxx	2022-01-22 15:28:04.177476693 +0000
+++ docs/exts/docs_build/docs_builder.py	2022-01-22 15:48:36.975860350 +0000
@@ -217,7 +217,7 @@
             "-T",  # show full traceback on exception
             "--color",  # do emit colored output
             "-b",  # builder to use
-            "html",
+            "epub",
             "-d",  # path for the cached environment and doctree files
             self._doctree_dir,
             "-c",
```
Hmm dos not work...



