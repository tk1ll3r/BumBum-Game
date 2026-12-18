package com.google.android.gms.analytics.internal;

import android.net.ConnectivityManager;
import android.net.NetworkInfo;
import android.os.Build;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.UnsupportedEncodingException;
import java.net.HttpURLConnection;
import java.net.MalformedURLException;
import java.net.URL;
import java.net.URLConnection;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.zip.GZIPOutputStream;

/* JADX INFO: loaded from: classes.dex */
class zzag extends zzd {
    private static final byte[] zzIw = "\n".getBytes();
    private final String zzBW;
    private final zzai zzIv;

    private class zza {
        private int zzIx;
        private ByteArrayOutputStream zzIy = new ByteArrayOutputStream();

        public zza() {
        }

        public byte[] getPayload() {
            return this.zzIy.toByteArray();
        }

        public boolean zzj(zzaa zzaaVar) {
            com.google.android.gms.common.internal.zzv.zzr(zzaaVar);
            if (this.zzIx + 1 > zzag.this.zzgI().zzib()) {
                return false;
            }
            String strZza = zzag.this.zza(zzaaVar, false);
            if (strZza == null) {
                zzag.this.zzgH().zza(zzaaVar, "Error formatting hit");
                return true;
            }
            byte[] bytes = strZza.getBytes();
            int length = bytes.length;
            if (length > zzag.this.zzgI().zzhT()) {
                zzag.this.zzgH().zza(zzaaVar, "Hit size exceeds the maximum size limit");
                return true;
            }
            if (this.zzIy.size() > 0) {
                length++;
            }
            if (length + this.zzIy.size() > zzag.this.zzgI().zzhV()) {
                return false;
            }
            try {
                if (this.zzIy.size() > 0) {
                    this.zzIy.write(zzag.zzIw);
                }
                this.zzIy.write(bytes);
                this.zzIx++;
                return true;
            } catch (IOException e) {
                zzag.this.zze("Failed to write payload when batching hits", e);
                return true;
            }
        }

        public int zzjc() {
            return this.zzIx;
        }
    }

    zzag(zze zzeVar) {
        super(zzeVar);
        this.zzBW = zza("GoogleAnalytics", "4.5.0", Build.VERSION.RELEASE, zzal.zza(Locale.getDefault()), Build.MODEL, Build.ID);
        this.zzIv = new zzai(zzeVar.zzgG());
    }

    private int zza(URL url) {
        int responseCode;
        com.google.android.gms.common.internal.zzv.zzr(url);
        zzb("GET request", url);
        HttpURLConnection httpURLConnectionZzb = null;
        try {
            httpURLConnectionZzb = zzb(url);
            httpURLConnectionZzb.connect();
            zza(httpURLConnectionZzb);
            responseCode = httpURLConnectionZzb.getResponseCode();
            if (responseCode == 200) {
                zzfZ().zzgB();
            }
            zzb("GET status", Integer.valueOf(responseCode));
        } catch (IOException e) {
            zzd("Network GET connection error", e);
            responseCode = 0;
        } finally {
            if (httpURLConnectionZzb != null) {
                httpURLConnectionZzb.disconnect();
            }
        }
        return responseCode;
    }

    /* JADX WARN: Code duplicated, block: B:33:0x0087  */
    /* JADX WARN: Code duplicated, block: B:48:0x0082 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r2v10 */
    /* JADX WARN: Type inference failed for: r2v2 */
    /* JADX WARN: Type inference failed for: r2v3 */
    /* JADX WARN: Type inference failed for: r2v5, types: [java.net.HttpURLConnection] */
    /* JADX WARN: Type inference failed for: r2v9 */
    private int zza(URL url, byte[] bArr) throws Throwable {
        HttpURLConnection httpURLConnectionZzb;
        int responseCode;
        OutputStream outputStream = null;
        com.google.android.gms.common.internal.zzv.zzr(url);
        com.google.android.gms.common.internal.zzv.zzr(bArr);
        Integer numValueOf = Integer.valueOf(bArr.length);
        zzb("POST bytes, url", numValueOf, url);
        ?? r2 = numValueOf;
        if (zzgQ()) {
            String str = new String(bArr);
            zza("Post payload\n", str);
            r2 = str;
        }
        try {
            try {
                httpURLConnectionZzb = zzb(url);
                try {
                    httpURLConnectionZzb.setDoOutput(true);
                    httpURLConnectionZzb.setFixedLengthStreamingMode(bArr.length);
                    httpURLConnectionZzb.connect();
                    outputStream = httpURLConnectionZzb.getOutputStream();
                    outputStream.write(bArr);
                    zza(httpURLConnectionZzb);
                    responseCode = httpURLConnectionZzb.getResponseCode();
                    if (responseCode == 200) {
                        zzfZ().zzgB();
                    }
                    zzb("POST status", Integer.valueOf(responseCode));
                    if (outputStream != null) {
                        try {
                            outputStream.close();
                        } catch (IOException e) {
                            zze("Error closing http post connection output stream", e);
                        }
                    }
                    if (httpURLConnectionZzb != null) {
                        httpURLConnectionZzb.disconnect();
                    }
                } catch (IOException e2) {
                    e = e2;
                    zzd("Network POST connection error", e);
                    responseCode = 0;
                    if (outputStream != null) {
                        try {
                            outputStream.close();
                        } catch (IOException e3) {
                            zze("Error closing http post connection output stream", e3);
                        }
                    }
                    if (httpURLConnectionZzb != null) {
                        httpURLConnectionZzb.disconnect();
                    }
                }
            } catch (Throwable th) {
                th = th;
                if (0 != 0) {
                    try {
                        outputStream.close();
                    } catch (IOException e4) {
                        zze("Error closing http post connection output stream", e4);
                    }
                }
                if (r2 != 0) {
                    r2.disconnect();
                }
                throw th;
            }
        } catch (IOException e5) {
            e = e5;
            httpURLConnectionZzb = null;
        } catch (Throwable th2) {
            th = th2;
            r2 = 0;
            if (0 != 0) {
                outputStream.close();
            }
            if (r2 != 0) {
                r2.disconnect();
            }
            throw th;
        }
        return responseCode;
    }

    private static String zza(String str, String str2, String str3, String str4, String str5, String str6) {
        return String.format("%s/%s (Linux; U; Android %s; %s; %s Build/%s)", str, str2, str3, str4, str5, str6);
    }

    private void zza(StringBuilder sb, String str, String str2) throws UnsupportedEncodingException {
        if (sb.length() != 0) {
            sb.append('&');
        }
        sb.append(URLEncoder.encode(str, "UTF-8"));
        sb.append('=');
        sb.append(URLEncoder.encode(str2, "UTF-8"));
    }

    private void zza(HttpURLConnection httpURLConnection) throws IOException {
        InputStream inputStream = null;
        try {
            inputStream = httpURLConnection.getInputStream();
            do {
            } while (inputStream.read(new byte[1024]) > 0);
        } finally {
            if (inputStream != null) {
                try {
                    inputStream.close();
                } catch (IOException e) {
                    zze("Error closing http connection input stream", e);
                }
            }
        }
    }

    /* JADX WARN: Code duplicated, block: B:40:0x00c8  */
    /* JADX WARN: Code duplicated, block: B:60:0x00c3 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    private int zzb(URL url, byte[] bArr) throws Throwable {
        HttpURLConnection httpURLConnectionZzb;
        HttpURLConnection httpURLConnection;
        int responseCode;
        OutputStream outputStream = null;
        com.google.android.gms.common.internal.zzv.zzr(url);
        com.google.android.gms.common.internal.zzv.zzr(bArr);
        try {
            byte[] bArrZze = zze(bArr);
            zza("POST compressed size, ratio %, url", Integer.valueOf(bArrZze.length), Long.valueOf((100 * ((long) bArrZze.length)) / ((long) bArr.length)), url);
            if (bArrZze.length > bArr.length) {
                zzc("Compressed payload is larger then uncompressed. compressed, uncompressed", Integer.valueOf(bArrZze.length), Integer.valueOf(bArr.length));
            }
            if (zzgQ()) {
                zza("Post payload", "\n" + new String(bArr));
            }
            httpURLConnectionZzb = zzb(url);
            try {
                httpURLConnectionZzb.setDoOutput(true);
                httpURLConnectionZzb.addRequestProperty("Content-Encoding", "gzip");
                httpURLConnectionZzb.setFixedLengthStreamingMode(bArrZze.length);
                httpURLConnectionZzb.connect();
                OutputStream outputStream2 = httpURLConnectionZzb.getOutputStream();
                try {
                    outputStream2.write(bArrZze);
                    outputStream2.close();
                    OutputStream outputStream3 = null;
                    zza(httpURLConnectionZzb);
                    responseCode = httpURLConnectionZzb.getResponseCode();
                    if (responseCode == 200) {
                        zzfZ().zzgB();
                    }
                    zzb("POST status", Integer.valueOf(responseCode));
                    if (0 != 0) {
                        try {
                            outputStream3.close();
                        } catch (IOException e) {
                            zze("Error closing http compressed post connection output stream", e);
                        }
                    }
                    if (httpURLConnectionZzb != null) {
                        httpURLConnectionZzb.disconnect();
                    }
                } catch (IOException e2) {
                    e = e2;
                    outputStream = outputStream2;
                    httpURLConnection = httpURLConnectionZzb;
                    try {
                        zzd("Network compressed POST connection error", e);
                        responseCode = 0;
                        if (outputStream != null) {
                            try {
                                outputStream.close();
                            } catch (IOException e3) {
                                zze("Error closing http compressed post connection output stream", e3);
                            }
                        }
                        if (httpURLConnection != null) {
                            httpURLConnection.disconnect();
                        }
                    } catch (Throwable th) {
                        th = th;
                        httpURLConnectionZzb = httpURLConnection;
                        if (outputStream != null) {
                            try {
                                outputStream.close();
                            } catch (IOException e4) {
                                zze("Error closing http compressed post connection output stream", e4);
                            }
                        }
                        if (httpURLConnectionZzb != null) {
                            httpURLConnectionZzb.disconnect();
                        }
                        throw th;
                    }
                } catch (Throwable th2) {
                    th = th2;
                    outputStream = outputStream2;
                    if (outputStream != null) {
                        outputStream.close();
                    }
                    if (httpURLConnectionZzb != null) {
                        httpURLConnectionZzb.disconnect();
                    }
                    throw th;
                }
            } catch (IOException e5) {
                e = e5;
                httpURLConnection = httpURLConnectionZzb;
            } catch (Throwable th3) {
                th = th3;
            }
        } catch (IOException e6) {
            e = e6;
            httpURLConnection = null;
        } catch (Throwable th4) {
            th = th4;
            httpURLConnectionZzb = null;
        }
        return responseCode;
    }

    private URL zzb(zzaa zzaaVar, String str) {
        try {
            return new URL(zzaaVar.zziR() ? zzgI().zzid() + zzgI().zzif() + "?" + str : zzgI().zzie() + zzgI().zzif() + "?" + str);
        } catch (MalformedURLException e) {
            zze("Error trying to parse the hardcoded host url", e);
            return null;
        }
    }

    private static byte[] zze(byte[] bArr) throws IOException {
        ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
        GZIPOutputStream gZIPOutputStream = new GZIPOutputStream(byteArrayOutputStream);
        gZIPOutputStream.write(bArr);
        gZIPOutputStream.close();
        byteArrayOutputStream.close();
        return byteArrayOutputStream.toByteArray();
    }

    private boolean zzg(zzaa zzaaVar) {
        com.google.android.gms.common.internal.zzv.zzr(zzaaVar);
        String strZza = zza(zzaaVar, !zzaaVar.zziR());
        if (strZza == null) {
            zzgH().zza(zzaaVar, "Error formatting hit for upload");
            return true;
        }
        if (strZza.length() <= zzgI().zzhS()) {
            URL urlZzb = zzb(zzaaVar, strZza);
            if (urlZzb != null) {
                return zza(urlZzb) == 200;
            }
            zzaJ("Failed to build collect GET endpoint url");
            return false;
        }
        String strZza2 = zza(zzaaVar, false);
        if (strZza2 == null) {
            zzgH().zza(zzaaVar, "Error formatting hit for POST upload");
            return true;
        }
        byte[] bytes = strZza2.getBytes();
        if (bytes.length > zzgI().zzhU()) {
            zzgH().zza(zzaaVar, "Hit payload exceeds size limit");
            return true;
        }
        URL urlZzh = zzh(zzaaVar);
        if (urlZzh != null) {
            return zza(urlZzh, bytes) == 200;
        }
        zzaJ("Failed to build collect POST endpoint url");
        return false;
    }

    private URL zzh(zzaa zzaaVar) {
        try {
            return new URL(zzaaVar.zziR() ? zzgI().zzid() + zzgI().zzif() : zzgI().zzie() + zzgI().zzif());
        } catch (MalformedURLException e) {
            zze("Error trying to parse the hardcoded host url", e);
            return null;
        }
    }

    private String zzi(zzaa zzaaVar) {
        return String.valueOf(zzaaVar.zziO());
    }

    private URL zzja() {
        try {
            return new URL(zzgI().zzid() + zzgI().zzig());
        } catch (MalformedURLException e) {
            zze("Error trying to parse the hardcoded host url", e);
            return null;
        }
    }

    String zza(zzaa zzaaVar, boolean z) {
        com.google.android.gms.common.internal.zzv.zzr(zzaaVar);
        StringBuilder sb = new StringBuilder();
        try {
            for (Map.Entry<String, String> entry : zzaaVar.zzhe().entrySet()) {
                String key = entry.getKey();
                if (!"ht".equals(key) && !"qt".equals(key) && !"AppUID".equals(key) && !"z".equals(key) && !"_gmsv".equals(key)) {
                    zza(sb, key, entry.getValue());
                }
            }
            zza(sb, "ht", String.valueOf(zzaaVar.zziP()));
            zza(sb, "qt", String.valueOf(zzgG().currentTimeMillis() - zzaaVar.zziP()));
            if (zzgI().zzhP()) {
                zza(sb, "_gmsv", zzfZ().zzgy());
            }
            if (z) {
                long jZziS = zzaaVar.zziS();
                zza(sb, "z", jZziS != 0 ? String.valueOf(jZziS) : zzi(zzaaVar));
            }
            return sb.toString();
        } catch (UnsupportedEncodingException e) {
            zze("Failed to encode name or value", e);
            return null;
        }
    }

    List<Long> zza(List<zzaa> list, boolean z) {
        com.google.android.gms.common.internal.zzv.zzQ(!list.isEmpty());
        zza("Uploading batched hits. compression, count", Boolean.valueOf(z), Integer.valueOf(list.size()));
        zza zzaVar = new zza();
        ArrayList arrayList = new ArrayList();
        for (zzaa zzaaVar : list) {
            if (!zzaVar.zzj(zzaaVar)) {
                break;
            }
            arrayList.add(Long.valueOf(zzaaVar.zziO()));
        }
        if (zzaVar.zzjc() == 0) {
            return arrayList;
        }
        URL urlZzja = zzja();
        if (urlZzja == null) {
            zzaJ("Failed to build batching endpoint url");
            return Collections.emptyList();
        }
        int iZzb = z ? zzb(urlZzja, zzaVar.getPayload()) : zza(urlZzja, zzaVar.getPayload());
        if (200 == iZzb) {
            zza("Batched upload completed. Hits batched", Integer.valueOf(zzaVar.zzjc()));
            return arrayList;
        }
        zza("Network error uploading hits. status code", Integer.valueOf(iZzb));
        if (zzgI().zzij().contains(Integer.valueOf(iZzb))) {
            zzaI("Server instructed the client to stop batching");
            this.zzIv.start();
        }
        return Collections.emptyList();
    }

    HttpURLConnection zzb(URL url) throws IOException {
        URLConnection uRLConnectionOpenConnection = url.openConnection();
        if (!(uRLConnectionOpenConnection instanceof HttpURLConnection)) {
            throw new IOException("Failed to obtain http connection");
        }
        HttpURLConnection httpURLConnection = (HttpURLConnection) uRLConnectionOpenConnection;
        httpURLConnection.setDefaultUseCaches(false);
        httpURLConnection.setConnectTimeout(zzgI().zzis());
        httpURLConnection.setReadTimeout(zzgI().zzit());
        httpURLConnection.setInstanceFollowRedirects(false);
        httpURLConnection.setRequestProperty("User-Agent", this.zzBW);
        httpURLConnection.setDoInput(true);
        return httpURLConnection;
    }

    public List<Long> zzg(List<zzaa> list) {
        boolean z;
        boolean z2 = true;
        zzgF();
        zzgR();
        com.google.android.gms.common.internal.zzv.zzr(list);
        if (zzgI().zzij().isEmpty() || !this.zzIv.zzt(zzgI().zzic() * 1000)) {
            z2 = false;
            z = false;
        } else {
            z = zzgI().zzih() != zzl.NONE;
            if (zzgI().zzii() != zzn.GZIP) {
                z2 = false;
            }
        }
        return z ? zza(list, z2) : zzh(list);
    }

    @Override // com.google.android.gms.analytics.internal.zzd
    protected void zzgb() {
        zza("Network initialized. User agent", this.zzBW);
    }

    List<Long> zzh(List<zzaa> list) {
        ArrayList arrayList = new ArrayList(list.size());
        for (zzaa zzaaVar : list) {
            if (!zzg(zzaaVar)) {
                break;
            }
            arrayList.add(Long.valueOf(zzaaVar.zziO()));
            if (arrayList.size() >= zzgI().zzia()) {
                break;
            }
        }
        return arrayList;
    }

    public boolean zziZ() {
        NetworkInfo activeNetworkInfo;
        zzgF();
        zzgR();
        try {
            activeNetworkInfo = ((ConnectivityManager) getContext().getSystemService("connectivity")).getActiveNetworkInfo();
        } catch (SecurityException e) {
            activeNetworkInfo = null;
        }
        if (activeNetworkInfo != null && activeNetworkInfo.isConnected()) {
            return true;
        }
        zzaF("No network connectivity");
        return false;
    }
}