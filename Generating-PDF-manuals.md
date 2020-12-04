Here are ad-hoc guides how to generate PDF versions of open source manuals

# Building Debian Packages with git-buildpackage

Official docs are HTML only (including public pages):
- online: https://honk.sigxcpu.org/projects/git-buildpackage/manual-html/ (referenced from: https://wiki.debian.org/PackagingWithGit?action=print)
- as part of Debian 10 package `git-buildpackage`: `/usr/share/doc/git-buildpackage/manual-html/`

I used these commands to build PDF version on `Debian 10`:

```bash
sudo apt-get install python-setuptools xsltproc gtk-doc-tools docbook-to-man dblatex

mkdir ~/src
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

