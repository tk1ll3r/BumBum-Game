package defpackage;

import android.os.AsyncTask;
import android.text.TextUtils;
import com.google.android.gms.ads.identifier.AdvertisingIdClient;
import com.google.android.gms.common.GooglePlayServicesNotAvailableException;
import com.google.android.gms.common.GooglePlayServicesRepairableException;

/* JADX INFO: loaded from: classes.dex */
final class fq extends AsyncTask {
    private /* synthetic */ fp a;
    private final /* synthetic */ String b;

    fq(fp fpVar, String str) {
        this.a = fpVar;
        this.b = str;
    }

    @Override // android.os.AsyncTask
    protected final /* synthetic */ Object doInBackground(Object... objArr) {
        return a();
    }

    @Override // android.os.AsyncTask
    protected final /* synthetic */ void onPostExecute(Object obj) {
        String str = (String) obj;
        if (TextUtils.isEmpty(str)) {
            return;
        }
        this.a.a.c.m(str);
        this.a.a.e.h(this.a.a.c.d(), this.a.a.c.e(), str, "fb_mobile_purchase", this.b, fl.e(this.a.a), fl.f(this.a.a));
    }

    private String a() {
        AdvertisingIdClient.Info advertisingIdInfo;
        try {
            advertisingIdInfo = AdvertisingIdClient.getAdvertisingIdInfo(this.a.a.b.getApplicationContext());
        } catch (GooglePlayServicesNotAvailableException e) {
            e.printStackTrace();
            advertisingIdInfo = null;
        } catch (GooglePlayServicesRepairableException e2) {
            e2.printStackTrace();
            advertisingIdInfo = null;
        } catch (Exception e3) {
            e3.printStackTrace();
            advertisingIdInfo = null;
        }
        try {
            return advertisingIdInfo.getId();
        } catch (Exception e4) {
            e4.printStackTrace();
            return null;
        }
    }
}