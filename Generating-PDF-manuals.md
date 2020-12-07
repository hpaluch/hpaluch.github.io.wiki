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
