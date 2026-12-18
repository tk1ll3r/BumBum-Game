package defpackage;

import com.facebook.appevents.AppEventsConstants;
import java.io.BufferedWriter;
import java.io.Closeable;
import java.io.EOFException;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.OutputStreamWriter;
import java.io.Writer;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes.dex */
public final class ac implements Closeable {
    private static Pattern a = Pattern.compile("[a-z0-9_-]{1,120}");
    private static final OutputStream p = new ae();
    private final File b;
    private final File c;
    private final File d;
    private final File e;
    private final int f;
    private long g;
    private final int h;
    private Writer j;
    private int l;
    private long i = 0;
    private final LinkedHashMap k = new LinkedHashMap(0, 0.75f, true);
    private long m = 0;
    private ThreadPoolExecutor n = new ThreadPoolExecutor(0, 1, 60, TimeUnit.SECONDS, new LinkedBlockingQueue());
    private final Callable o = new ad(this);

    private ac(File file, int i, int i2, long j) {
        this.b = file;
        this.f = i;
        this.c = new File(file, "journal");
        this.d = new File(file, "journal.tmp");
        this.e = new File(file, "journal.bkp");
        this.h = i2;
        this.g = j;
    }

    public static ac a(File file, int i, int i2, long j) throws IOException {
        if (j <= 0) {
            throw new IllegalArgumentException("maxSize <= 0");
        }
        File file2 = new File(file, "journal.bkp");
        if (file2.exists()) {
            File file3 = new File(file, "journal");
            if (file3.exists()) {
                file2.delete();
            } else {
                a(file2, file3, false);
            }
        }
        ac acVar = new ac(file, 1, 1, j);
        if (acVar.c.exists()) {
            try {
                acVar.c();
                acVar.d();
                return acVar;
            } catch (IOException e) {
                System.out.println("DiskLruCache " + file + " is corrupt: " + e.getMessage() + ", removing");
                acVar.close();
                ci.a(acVar.b);
            }
        }
        file.mkdirs();
        ac acVar2 = new ac(file, 1, 1, j);
        acVar2.e();
        return acVar2;
    }

    private void c() {
        String strSubstring;
        cg cgVar = new cg(new FileInputStream(this.c), ci.a);
        try {
            String strA = cgVar.a();
            String strA2 = cgVar.a();
            String strA3 = cgVar.a();
            String strA4 = cgVar.a();
            String strA5 = cgVar.a();
            if (!"libcore.io.DiskLruCache".equals(strA) || !AppEventsConstants.EVENT_PARAM_VALUE_YES.equals(strA2) || !Integer.toString(this.f).equals(strA3) || !Integer.toString(this.h).equals(strA4) || !"".equals(strA5)) {
                throw new IOException("unexpected journal header: [" + strA + ", " + strA2 + ", " + strA4 + ", " + strA5 + "]");
            }
            int i = 0;
            while (true) {
                try {
                    String strA6 = cgVar.a();
                    int iIndexOf = strA6.indexOf(32);
                    if (iIndexOf == -1) {
                        throw new IOException("unexpected journal line: " + strA6);
                    }
                    int i2 = iIndexOf + 1;
                    int iIndexOf2 = strA6.indexOf(32, i2);
                    if (iIndexOf2 == -1) {
                        String strSubstring2 = strA6.substring(i2);
                        if (iIndexOf == 6 && strA6.startsWith("REMOVE")) {
                            this.k.remove(strSubstring2);
                        } else {
                            strSubstring = strSubstring2;
                        }
                        i++;
                    } else {
                        strSubstring = strA6.substring(i2, iIndexOf2);
                    }
                    ah ahVar = (ah) this.k.get(strSubstring);
                    if (ahVar == null) {
                        ahVar = new ah(this, strSubstring, (byte) 0);
                        this.k.put(strSubstring, ahVar);
                    }
                    if (iIndexOf2 != -1 && iIndexOf == 5 && strA6.startsWith("CLEAN")) {
                        String[] strArrSplit = strA6.substring(iIndexOf2 + 1).split(" ");
                        ahVar.c = true;
                        ahVar.d = null;
                        ahVar.a(strArrSplit);
                    } else if (iIndexOf2 != -1 || iIndexOf != 5 || !strA6.startsWith("DIRTY")) {
                        if (iIndexOf2 != -1 || iIndexOf != 4 || !strA6.startsWith("READ")) {
                            throw new IOException("unexpected journal line: " + strA6);
                        }
                    } else {
                        ahVar.d = new af(this, ahVar, (byte) 0);
                    }
                    i++;
                } catch (EOFException e) {
                    this.l = i - this.k.size();
                    if (cgVar.b == -1) {
                        e();
                    } else {
                        this.j = new BufferedWriter(new OutputStreamWriter(new FileOutputStream(this.c, true), ci.a));
                    }
                    ci.a(cgVar);
                    return;
                }
            }
        } catch (Throwable th) {
            ci.a(cgVar);
            throw th;
        }
    }

    private void d() throws IOException {
        a(this.d);
        Iterator it = this.k.values().iterator();
        while (it.hasNext()) {
            ah ahVar = (ah) it.next();
            if (ahVar.d == null) {
                for (int i = 0; i < this.h; i++) {
                    this.i += ahVar.b[i];
                }
            } else {
                ahVar.d = null;
                for (int i2 = 0; i2 < this.h; i2++) {
                    a(ahVar.a(i2));
                    a(ahVar.b(i2));
                }
                it.remove();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public synchronized void e() {
        if (this.j != null) {
            this.j.close();
        }
        BufferedWriter bufferedWriter = new BufferedWriter(new OutputStreamWriter(new FileOutputStream(this.d), ci.a));
        try {
            bufferedWriter.write("libcore.io.DiskLruCache");
            bufferedWriter.write("\n");
            bufferedWriter.write(AppEventsConstants.EVENT_PARAM_VALUE_YES);
            bufferedWriter.write("\n");
            bufferedWriter.write(Integer.toString(this.f));
            bufferedWriter.write("\n");
            bufferedWriter.write(Integer.toString(this.h));
            bufferedWriter.write("\n");
            bufferedWriter.write("\n");
            for (ah ahVar : this.k.values()) {
                if (ahVar.d != null) {
                    bufferedWriter.write("DIRTY " + ahVar.a + '\n');
                } else {
                    bufferedWriter.write("CLEAN " + ahVar.a + ahVar.a() + '\n');
                }
            }
            bufferedWriter.close();
            if (this.c.exists()) {
                a(this.c, this.e, true);
            }
            a(this.d, this.c, false);
            this.e.delete();
            this.j = new BufferedWriter(new OutputStreamWriter(new FileOutputStream(this.c, true), ci.a));
        } catch (Throwable th) {
            bufferedWriter.close();
            throw th;
        }
    }

    private static void a(File file) throws IOException {
        if (file.exists() && !file.delete()) {
            throw new IOException();
        }
    }

    private static void a(File file, File file2, boolean z) throws IOException {
        if (z) {
            a(file2);
        }
        if (!file.renameTo(file2)) {
            throw new IOException();
        }
    }

    public final synchronized ai a(String str) {
        ai aiVar = null;
        synchronized (this) {
            g();
            c(str);
            ah ahVar = (ah) this.k.get(str);
            if (ahVar != null && ahVar.c) {
                InputStream[] inputStreamArr = new InputStream[this.h];
                for (int i = 0; i < this.h; i++) {
                    try {
                        inputStreamArr[i] = new FileInputStream(ahVar.a(i));
                    } catch (FileNotFoundException e) {
                        for (int i2 = 0; i2 < this.h && inputStreamArr[i2] != null; i2++) {
                            ci.a(inputStreamArr[i2]);
                        }
                    }
                }
                this.l++;
                this.j.append((CharSequence) ("READ " + str + '\n'));
                if (f()) {
                    this.n.submit(this.o);
                }
                aiVar = new ai(this, str, ahVar.e, inputStreamArr, ahVar.b, (byte) 0);
            }
        }
        return aiVar;
    }

    synchronized af a(String str, long j) {
        ah ahVar;
        af afVar;
        g();
        c(str);
        ah ahVar2 = (ah) this.k.get(str);
        if (-1 == -1 || (ahVar2 != null && ahVar2.e == -1)) {
            if (ahVar2 == null) {
                ah ahVar3 = new ah(this, str, (byte) 0);
                this.k.put(str, ahVar3);
                ahVar = ahVar3;
            } else if (ahVar2.d != null) {
                afVar = null;
            } else {
                ahVar = ahVar2;
            }
            afVar = new af(this, ahVar, (byte) 0);
            ahVar.d = afVar;
            this.j.write("DIRTY " + str + '\n');
            this.j.flush();
        } else {
            afVar = null;
        }
        return afVar;
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Code duplicated, block: B:21:0x002e A[Catch: all -> 0x000e, TryCatch #0 {, blocks: (B:4:0x0002, B:6:0x0008, B:7:0x000d, B:12:0x0013, B:15:0x0018, B:31:0x007c, B:33:0x0082, B:34:0x0099, B:35:0x009a, B:37:0x00a4, B:38:0x00a8, B:17:0x001c, B:19:0x0020, B:21:0x002e, B:23:0x0057, B:24:0x0060, B:26:0x006d, B:28:0x0073, B:46:0x00da, B:39:0x00ac, B:41:0x00b2, B:43:0x00b8, B:44:0x00d2, B:45:0x00d6), top: B:48:0x0002 }] */
    /* JADX WARN: Code duplicated, block: B:23:0x0057 A[Catch: all -> 0x000e, TryCatch #0 {, blocks: (B:4:0x0002, B:6:0x0008, B:7:0x000d, B:12:0x0013, B:15:0x0018, B:31:0x007c, B:33:0x0082, B:34:0x0099, B:35:0x009a, B:37:0x00a4, B:38:0x00a8, B:17:0x001c, B:19:0x0020, B:21:0x002e, B:23:0x0057, B:24:0x0060, B:26:0x006d, B:28:0x0073, B:46:0x00da, B:39:0x00ac, B:41:0x00b2, B:43:0x00b8, B:44:0x00d2, B:45:0x00d6), top: B:48:0x0002 }] */
    /* JADX WARN: Code duplicated, block: B:28:0x0073 A[Catch: all -> 0x000e, TRY_LEAVE, TryCatch #0 {, blocks: (B:4:0x0002, B:6:0x0008, B:7:0x000d, B:12:0x0013, B:15:0x0018, B:31:0x007c, B:33:0x0082, B:34:0x0099, B:35:0x009a, B:37:0x00a4, B:38:0x00a8, B:17:0x001c, B:19:0x0020, B:21:0x002e, B:23:0x0057, B:24:0x0060, B:26:0x006d, B:28:0x0073, B:46:0x00da, B:39:0x00ac, B:41:0x00b2, B:43:0x00b8, B:44:0x00d2, B:45:0x00d6), top: B:48:0x0002 }] */
    /* JADX WARN: Code duplicated, block: B:39:0x00ac A[Catch: all -> 0x000e, TryCatch #0 {, blocks: (B:4:0x0002, B:6:0x0008, B:7:0x000d, B:12:0x0013, B:15:0x0018, B:31:0x007c, B:33:0x0082, B:34:0x0099, B:35:0x009a, B:37:0x00a4, B:38:0x00a8, B:17:0x001c, B:19:0x0020, B:21:0x002e, B:23:0x0057, B:24:0x0060, B:26:0x006d, B:28:0x0073, B:46:0x00da, B:39:0x00ac, B:41:0x00b2, B:43:0x00b8, B:44:0x00d2, B:45:0x00d6), top: B:48:0x0002 }] */
    /* JADX WARN: Code duplicated, block: B:41:0x00b2 A[Catch: all -> 0x000e, TryCatch #0 {, blocks: (B:4:0x0002, B:6:0x0008, B:7:0x000d, B:12:0x0013, B:15:0x0018, B:31:0x007c, B:33:0x0082, B:34:0x0099, B:35:0x009a, B:37:0x00a4, B:38:0x00a8, B:17:0x001c, B:19:0x0020, B:21:0x002e, B:23:0x0057, B:24:0x0060, B:26:0x006d, B:28:0x0073, B:46:0x00da, B:39:0x00ac, B:41:0x00b2, B:43:0x00b8, B:44:0x00d2, B:45:0x00d6), top: B:48:0x0002 }] */
    /* JADX WARN: Code duplicated, block: B:43:0x00b8 A[Catch: all -> 0x000e, TryCatch #0 {, blocks: (B:4:0x0002, B:6:0x0008, B:7:0x000d, B:12:0x0013, B:15:0x0018, B:31:0x007c, B:33:0x0082, B:34:0x0099, B:35:0x009a, B:37:0x00a4, B:38:0x00a8, B:17:0x001c, B:19:0x0020, B:21:0x002e, B:23:0x0057, B:24:0x0060, B:26:0x006d, B:28:0x0073, B:46:0x00da, B:39:0x00ac, B:41:0x00b2, B:43:0x00b8, B:44:0x00d2, B:45:0x00d6), top: B:48:0x0002 }] */
    /* JADX WARN: Code duplicated, block: B:45:0x00d6 A[Catch: all -> 0x000e, TryCatch #0 {, blocks: (B:4:0x0002, B:6:0x0008, B:7:0x000d, B:12:0x0013, B:15:0x0018, B:31:0x007c, B:33:0x0082, B:34:0x0099, B:35:0x009a, B:37:0x00a4, B:38:0x00a8, B:17:0x001c, B:19:0x0020, B:21:0x002e, B:23:0x0057, B:24:0x0060, B:26:0x006d, B:28:0x0073, B:46:0x00da, B:39:0x00ac, B:41:0x00b2, B:43:0x00b8, B:44:0x00d2, B:45:0x00d6), top: B:48:0x0002 }] */
    /* JADX WARN: Code duplicated, block: B:46:0x00da A[Catch: all -> 0x000e, TRY_LEAVE, TryCatch #0 {, blocks: (B:4:0x0002, B:6:0x0008, B:7:0x000d, B:12:0x0013, B:15:0x0018, B:31:0x007c, B:33:0x0082, B:34:0x0099, B:35:0x009a, B:37:0x00a4, B:38:0x00a8, B:17:0x001c, B:19:0x0020, B:21:0x002e, B:23:0x0057, B:24:0x0060, B:26:0x006d, B:28:0x0073, B:46:0x00da, B:39:0x00ac, B:41:0x00b2, B:43:0x00b8, B:44:0x00d2, B:45:0x00d6), top: B:48:0x0002 }] */
    /* JADX WARN: Code duplicated, block: B:54:0x00d2 A[SYNTHETIC] */
    public synchronized void a(af afVar, boolean z) {
        File fileB;
        synchronized (this) {
            ah ahVar = afVar.a;
            if (ahVar.d != afVar) {
                throw new IllegalStateException();
            }
            if (z && !ahVar.c) {
                for (int i = 0; i < this.h; i++) {
                    if (!afVar.b[i]) {
                        afVar.a();
                        throw new IllegalStateException("Newly created entry didn't create value for index " + i);
                    }
                    if (!ahVar.b(i).exists()) {
                        afVar.a();
                    }
                }
                for (int i2 = 0; i2 < this.h; i2++) {
                    fileB = ahVar.b(i2);
                    if (z) {
                        if (fileB.exists()) {
                            File fileA = ahVar.a(i2);
                            fileB.renameTo(fileA);
                            long j = ahVar.b[i2];
                            long length = fileA.length();
                            ahVar.b[i2] = length;
                            this.i = (this.i - j) + length;
                        }
                    } else {
                        a(fileB);
                    }
                }
                this.l++;
                ahVar.d = null;
                if (ahVar.c | z) {
                    this.k.remove(ahVar.a);
                    this.j.write("REMOVE " + ahVar.a + '\n');
                } else {
                    ahVar.c = true;
                    this.j.write("CLEAN " + ahVar.a + ahVar.a() + '\n');
                    if (z) {
                        long j2 = this.m;
                        this.m = 1 + j2;
                        ahVar.e = j2;
                    }
                }
                this.j.flush();
                if (this.i <= this.g) {
                    this.n.submit(this.o);
                } else {
                    this.n.submit(this.o);
                }
            } else {
                while (i2 < this.h) {
                    fileB = ahVar.b(i2);
                    if (z) {
                        if (fileB.exists()) {
                            File fileA2 = ahVar.a(i2);
                            fileB.renameTo(fileA2);
                            long j3 = ahVar.b[i2];
                            long length2 = fileA2.length();
                            ahVar.b[i2] = length2;
                            this.i = (this.i - j3) + length2;
                        }
                    } else {
                        a(fileB);
                    }
                }
                this.l++;
                ahVar.d = null;
                if (ahVar.c | z) {
                    this.k.remove(ahVar.a);
                    this.j.write("REMOVE " + ahVar.a + '\n');
                } else {
                    ahVar.c = true;
                    this.j.write("CLEAN " + ahVar.a + ahVar.a() + '\n');
                    if (z) {
                        long j4 = this.m;
                        this.m = 1 + j4;
                        ahVar.e = j4;
                    }
                }
                this.j.flush();
                if (this.i <= this.g || f()) {
                    this.n.submit(this.o);
                }
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean f() {
        return this.l >= 2000 && this.l >= this.k.size();
    }

    public final synchronized boolean b(String str) {
        boolean z;
        synchronized (this) {
            g();
            c(str);
            ah ahVar = (ah) this.k.get(str);
            if (ahVar == null || ahVar.d != null) {
                z = false;
            } else {
                for (int i = 0; i < this.h; i++) {
                    File fileA = ahVar.a(i);
                    if (fileA.exists() && !fileA.delete()) {
                        throw new IOException("failed to delete " + fileA);
                    }
                    this.i -= ahVar.b[i];
                    ahVar.b[i] = 0;
                }
                this.l++;
                this.j.append((CharSequence) ("REMOVE " + str + '\n'));
                this.k.remove(str);
                if (f()) {
                    this.n.submit(this.o);
                }
                z = true;
            }
        }
        return z;
    }

    private void g() {
        if (this.j == null) {
            throw new IllegalStateException("cache is closed");
        }
    }

    public final synchronized void a() {
        g();
        h();
        this.j.flush();
    }

    @Override // java.io.Closeable, java.lang.AutoCloseable
    public final synchronized void close() {
        if (this.j != null) {
            for (ah ahVar : new ArrayList(this.k.values())) {
                if (ahVar.d != null) {
                    ahVar.d.a();
                }
            }
            h();
            this.j.close();
            this.j = null;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void h() {
        while (this.i > this.g) {
            b((String) ((Map.Entry) this.k.entrySet().iterator().next()).getKey());
        }
    }

    private static void c(String str) {
        if (!a.matcher(str).matches()) {
            throw new IllegalArgumentException("keys must match regex [a-z0-9_-]{1,120}: \"" + str + "\"");
        }
    }
}