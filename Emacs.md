# Emacs notes

After many years using Vim I decided that I should also try Emacs to see its
pros and cons.

Shortcut modifiers:
- `C` - `Control`
- `M` - Meta - today known as `Alt`
- `S` - `Shift`

# Commands

- `M-x` + write command name + ENTER, for example `info` will open Info help viewer.
- `M-!` run shell. Warning: on my keyboard I have to use Right `Alt`-`Shift`-`1` key
  (because `Left Alt`+`Shift` switches keyboard layouts on my machine)

# Emacs modes

Even Emacs has so called "Modes" where different hot-keys. Current  mode
name is shown  as last expression in standard brackets, for example:

* `(Info Narrow)` - Info viewer mode
* `(C/*l Abbrev)` - when editing `*.c` file,
   commands can be found on https://www.gnu.org/software/emacs/manual/html_mono/ccmode.html#Commands
* `(Fundamental)` - plain text
* `(nXML Valid Fill)` - when editing `*.xml` file

These are "Major modes" specific to some file format.

Note many modes are described on: https://www.gnu.org/software/emacs/manual/

## Info mode commands

- `d` return to Top Directory node (list of all Info files)
- TAB - next menu item
- S-TAB - previous menu item
- ENTER - go to node
- `L` (capital `L` - `Shift`+`l`) - list of visited nodes
- `<` - go to 1st node in current manual
- `m` + menu item name - quick search and go
- `n` - Next node in navigation
- `p` - go to node marked `Prev:` on top bar (NOT in history!)
- `u` - Up node in navigation 
- `l` - go to previous node in history

# Files

- `C-x C-f` - will be asked for filename - existing will be open, not-existing created.
  You can use famous TAB for filename expansions
- `C-x C-s` - Save
- `C-x C-w` - Save as
- `C-x C-c` - save and Exit (will not ask if files are saved).

# Buffers

Buffers are containers holding content. Buffer name is surrounded with
asterisks (`*`).

Important keys:
- `C-x LEFT-ARROW` or `C-x RIGHT-ARROW` - select previous/next buffer
- `C-x C-b` - list of buffers. you can use arrows and press ENTER when on buffer name
  to select that buffer
- `C-x k` kill active buffer - you will be asked to confirm name of buffer to kill
 

Copy & Paste:
1. go to start position of region and press `C`-`SPACE`
2. go to end of region and
3. press `M`-`w` to just copy it to kill buffer
4. go to target position (where you want to copy text)
   and press `C`-`y` to Paste (yank).

Cut & Paste
- just replace `M`-`w` in step 3. with `C`-`w` (Control instead of Alt)
- you can also "kill text to the end of line with `C`-`k` instead of `C`-`w`

Undo:
- `C`-`/`

# Windows

Windows are basically split regions of screen.

Keys:
- `C-x o` (small letter "ou") -  Selects another Window,
  from https://ftp.gnu.org/old-gnu/Manuals/emacs-20.7/html_node/emacs_162.html
- `C-x 0` (number zero) - closes current Window
  from https://stackoverflow.com/a/17961482

Note: some functions will happily open another window without asking.

# More resources

You may find also helpful Emacs Reference cards on:
- https://www.gnu.org/software/emacs/refcards/index.html

