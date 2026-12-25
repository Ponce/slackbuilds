untrusted comment: verify with openbsd-80-base.pub
RWSMSt0erHTctdPD9VIUG9iJ+qBgE+JAHqBZNrkOHJQ0xHEBJkr/tsUX7ObwUAUJwRhivcoDM7IHsfeX1vlD7LTUzRsPPO5MjAg=

OpenBSD 8.0 errata 040, December 24, 2026:

smtpd(8) wrote before a stack buffer when removing the trailing dot
of an empty MX host name.

Apply by doing:
    signify -Vep /etc/signify/openbsd-80-base.pub -x 040_smtpddns.patch.sig \
        -m - | (cd /usr/src && patch -p0)

And then rebuild and install smtpd and smtpctl:
    cd /usr/src/usr.sbin/smtpd
    make obj
    make
    make install

Index: usr.sbin/smtpd/dns.c
===================================================================
RCS file: /cvs/src/usr.sbin/smtpd/dns.c,v
diff -u -p -r1.93 dns.c
--- usr.sbin/smtpd/dns.c	12 Jul 2026 23:00:50 -0000	1.93
+++ usr.sbin/smtpd/dns.c	17 Dec 2026 18:23:25 -0000
@@ -231,7 +231,7 @@ dns_dispatch_mx(struct asr_result *ar, v
 	struct dns_query	 q;
 	struct dns_rr		 rr;
 	char			 buf[512];
-	size_t			 found;
+	size_t			 found, len;
 	int			 nullmx = 0;
 
 	if (ar->ar_h_errno && ar->ar_h_errno != NO_DATA &&
@@ -262,7 +262,8 @@ dns_dispatch_mx(struct asr_result *ar, v
 			continue;
 
 		print_dname(rr.rr.mx.exchange, buf, sizeof(buf));
-		buf[strlen(buf) - 1] = '\0';
+		if ((len = strlen(buf)) > 0)
+			buf[len - 1] = '\0';
 
 		if ((rr.rr.mx.preference == 0 && !strcmp(buf, "")) ||
 		    !strcmp(buf, "localhost")) {
@@ -298,6 +299,7 @@ dns_dispatch_mx_preference(struct asr_re
 	struct dns_query	 q;
 	struct dns_rr		 rr;
 	char			 buf[512];
+	size_t			 len;
 	int			 error;
 
 	if (ar->ar_h_errno) {
@@ -320,7 +322,8 @@ dns_dispatch_mx_preference(struct asr_re
 			if (rr.rr_type != T_MX)
 				continue;
 			print_dname(rr.rr.mx.exchange, buf, sizeof(buf));
-			buf[strlen(buf) - 1] = '\0';
+			if ((len = strlen(buf)) > 0)
+				buf[len - 1] = '\0';
 			if (!strcasecmp(s->name, buf)) {
 				error = DNS_OK;
 				break;
Index: usr.sbin/smtpd/spfwalk.c
===================================================================
RCS file: /cvs/src/usr.sbin/smtpd/spfwalk.c,v
diff -u -p -r1.21 spfwalk.c
--- usr.sbin/smtpd/spfwalk.c	12 Jul 2026 23:00:50 -0000	1.21
+++ usr.sbin/smtpd/spfwalk.c	17 Dec 2026 18:23:25 -0000
@@ -165,6 +165,7 @@ dispatch_txt(struct dns_rr *rr, struct t
 	char buf[4096];
 	char *argv[512];
 	char buf2[512];
+	size_t len;
 	struct target ltgt;
 	struct in6_addr ina;
 	char **ap = argv;
@@ -217,7 +218,8 @@ dispatch_txt(struct dns_rr *rr, struct t
 		}
 		if (strcasecmp("a", *ap) == 0) {
 			print_dname(rr->rr_dname, buf2, sizeof(buf2));
-			buf2[strlen(buf2) - 1] = '\0';
+			if ((len = strlen(buf2)) > 0)
+				buf2[len - 1] = '\0';
 			ltgt.dispatch = dispatch_a;
 			lookup_record(T_A, buf2, &ltgt);
 			ltgt.dispatch = dispatch_aaaa;
@@ -251,7 +253,8 @@ dispatch_txt(struct dns_rr *rr, struct t
 		}
 		if (strcasecmp("mx", *ap) == 0) {
 			print_dname(rr->rr_dname, buf2, sizeof(buf2));
-			buf2[strlen(buf2) - 1] = '\0';
+			if ((len = strlen(buf2)) > 0)
+				buf2[len - 1] = '\0';
 			ltgt.dispatch = dispatch_mx;
 			lookup_record(T_MX, buf2, &ltgt);
 			continue;
@@ -272,15 +275,17 @@ void
 dispatch_mx(struct dns_rr *rr, struct target *tgt)
 {
 	char buf[512];
+	size_t len;
 	struct target ltgt;
 
 	if (rr->rr_type != T_MX)
 		return;
 
 	print_dname(rr->rr.mx.exchange, buf, sizeof(buf));
-	buf[strlen(buf) - 1] = '\0';
-	if (buf[strlen(buf) - 1] == '.')
-		buf[strlen(buf) - 1] = '\0';
+	if ((len = strlen(buf)) > 0)
+		buf[--len] = '\0';
+	if (len > 0 && buf[len - 1] == '.')
+		buf[len - 1] = '\0';
 
 	ltgt = *tgt;
 	ltgt.dispatch = dispatch_a;
Index: usr.sbin/smtpd/unpack_dns.c
===================================================================
RCS file: /cvs/src/usr.sbin/smtpd/unpack_dns.c,v
diff -u -p -r1.5 unpack_dns.c
--- usr.sbin/smtpd/unpack_dns.c	4 Apr 2026 11:01:41 -0000	1.5
+++ usr.sbin/smtpd/unpack_dns.c	17 Dec 2026 18:23:25 -0000
@@ -287,7 +287,7 @@ unpack_dname(struct unpack *p, char *dst
 		p->err = "bad domain name";
 		return (-1);
 	}
-	if (e < 0 || e > MAXDNAME) {
+	if (e < 0 || e > MAXCDNAME) {
 		p->err = "domain name too long";
 		return (-1);
 	}
