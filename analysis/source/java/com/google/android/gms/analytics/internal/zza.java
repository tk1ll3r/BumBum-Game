package com.google.android.gms.analytics.internal;

import android.text.TextUtils;
import com.google.android.gms.ads.identifier.AdvertisingIdClient;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.math.BigInteger;
import java.security.MessageDigest;
import java.util.Locale;

/* JADX INFO: loaded from: classes.dex */
public class zza extends zzd {
    public static boolean zzFo;
    private AdvertisingIdClient.Info zzFp;
    private final zzai zzFq;
    private String zzFr;
    private boolean zzFs;
    private Object zzFt;

    zza(zze zzeVar) {
        super(zzeVar);
        this.zzFs = false;
        this.zzFt = new Object();
        this.zzFq = new zzai(zzeVar.zzgG());
    }

    private boolean zza(AdvertisingIdClient.Info info, AdvertisingIdClient.Info info2) {
        String strZzhJ;
        String id = info2 == null ? null : info2.getId();
        if (TextUtils.isEmpty(id)) {
            return true;
        }
        String strZzhI = zzgM().zzhI();
        synchronized (this.zzFt) {
            if (!this.zzFs) {
                this.zzFr = zzgu();
                this.zzFs = true;
            } else if (TextUtils.isEmpty(this.zzFr)) {
                String id2 = info != null ? info.getId() : null;
                if (id2 == null) {
                    return zzaE(id + strZzhI);
                }
                this.zzFr = zzaD(id2 + strZzhI);
            }
            String strZzaD = zzaD(id + strZzhI);
            if (TextUtils.isEmpty(strZzaD)) {
                return false;
            }
            if (strZzaD.equals(this.zzFr)) {
                return true;
            }
            if (TextUtils.isEmpty(this.zzFr)) {
                strZzhJ = strZzhI;
            } else {
                zzaF("Resetting the client id because Advertising Id changed.");
                strZzhJ = zzgM().zzhJ();
                zza("New client Id", strZzhJ);
            }
            return zzaE(id + strZzhJ);
        }
    }

    private static String zzaD(String str) {
        MessageDigest messageDigestZzaX = zzal.zzaX("MD5");
        if (messageDigestZzaX == null) {
            return null;
        }
        return String.format(Locale.US, "%032X", new BigInteger(1, messageDigestZzaX.digest(str.getBytes())));
    }

    private boolean zzaE(String str) {
        try {
            String strZzaD = zzaD(str);
            zzaF("Storing hashed adid.");
            FileOutputStream fileOutputStreamOpenFileOutput = getContext().openFileOutput("gaClientIdData", 0);
            fileOutputStreamOpenFileOutput.write(strZzaD.getBytes());
            fileOutputStreamOpenFileOutput.close();
            this.zzFr = strZzaD;
            return true;
        } catch (IOException e) {
            zze("Error creating hash file", e);
            return false;
        }
    }

    private synchronized AdvertisingIdClient.Info zzgs() {
        if (this.zzFq.zzt(1000L)) {
            this.zzFq.start();
            AdvertisingIdClient.Info infoZzgt = zzgt();
            if (zza(this.zzFp, infoZzgt)) {
                this.zzFp = infoZzgt;
            } else {
                zzaJ("Failed to reset client id on adid change. Not using adid");
                this.zzFp = new AdvertisingIdClient.Info("", false);
            }
        }
        return this.zzFp;
    }

    @Override // com.google.android.gms.analytics.internal.zzd
    protected void zzgb() {
    }

    public boolean zzgn() {
        zzgR();
        AdvertisingIdClient.Info infoZzgs = zzgs();
        return (infoZzgs == null || infoZzgs.isLimitAdTrackingEnabled()) ? false : true;
    }

    public String zzgr() {
        zzgR();
        AdvertisingIdClient.Info infoZzgs = zzgs();
        String id = infoZzgs != null ? infoZzgs.getId() : null;
        if (TextUtils.isEmpty(id)) {
            return null;
        }
        return id;
    }

    protected AdvertisingIdClient.Info zzgt() {
        try {
            return AdvertisingIdClient.getAdvertisingIdInfo(getContext());
        } catch (IllegalStateException e) {
            zzaI("IllegalStateException getting Ad Id Info. If you would like to see Audience reports, please ensure that you have added '<meta-data android:name=\"com.google.android.gms.version\" android:value=\"@integer/google_play_services_version\" />' to your application manifest file. See http://goo.gl/naFqQk for details.");
            return null;
        } catch (Throwable th) {
            if (zzFo) {
                return null;
            }
            zzFo = true;
            zzd("Error getting advertiser id", th);
            return null;
        }
    }

    protected String zzgu() {
        String str = null;
        try {
            FileInputStream fileInputStreamOpenFileInput = getContext().openFileInput("gaClientIdData");
            byte[] bArr = new byte[128];
            int i = fileInputStreamOpenFileInput.read(bArr, 0, 128);
            if (fileInputStreamOpenFileInput.available() > 0) {
                zzaI("Hash file seems corrupted, deleting it.");
                fileInputStreamOpenFileInput.close();
                getContext().deleteFile("gaClientIdData");
            } else if (i <= 0) {
                zzaF("Hash file is empty.");
                fileInputStreamOpenFileInput.close();
            } else {
                String str2 = new String(bArr, 0, i);
                try {
                    fileInputStreamOpenFileInput.close();
                    str = str2;
                } catch (FileNotFoundException e) {
                    str = str2;
                } catch (IOException e2) {
                    str = str2;
                    e = e2;
                    zzd("Error reading Hash file, deleting it", e);
                    getContext().deleteFile("gaClientIdData");
                    return str;
                }
            }
        } catch (FileNotFoundException e3) {
        } catch (IOException e4) {
            e = e4;
        }
        return str;
    }
}