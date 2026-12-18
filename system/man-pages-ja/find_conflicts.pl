#!/usr/bin/perl -w

# Find man pages in man-pages-ja that conflict with Slackware's.  Note
# that some of the stock "japanese" man pages might be only partially
# translated (still full of English), in which case it would be better
# to use man-pages-ja's version (and document the conflict).

# Note: This script does not belong in the package itself.

die "Run this *without* man-pages-ja installed\n"
  if </var/log/packages/man-pages-ja-*>;

$TMP = $ENV{TMP} // '/tmp/SBo';
$PKG = $TMP . '/package-man-pages-ja';

chdir($PKG . "/usr/man/ja")
  or die "Build a package first (but don't install it)\n";

for $page (<man*/*>) {
  print "usr/man/ja/$page\n" if -e "/usr/man/ja/$page";
}
