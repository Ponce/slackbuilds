#!/usr/bin/perl -w

# 20261217 bkw: makes the model list for the locomo README. included
# in the git repo so I know where it is, but this isn't part of the
# package.

die "usage: $0 /path/to/lomoco.rules\n" unless @ARGV == 1;

$/ = "\n\n";
while(<>) {
  next unless /#\s+"([^"]+?)",\s+"([^"]+)"/;
  my $model = $1;
  my $name = $2;
  /ATTRS\{idVendor\}=="([^"]+?)",\s*ATTRS\{idProduct\}=="([^"]+?)"/;
  my $vid = $1;
  my $pid = $2;
  printf "%-12s%-50s%s:%s\n", $model, $name, $vid, $pid;
}
