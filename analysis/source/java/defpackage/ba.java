package defpackage;

import android.os.AsyncTask;
import android.text.TextUtils;
import com.facebook.appevents.AppEventsConstants;
import com.google.android.gms.ads.identifier.AdvertisingIdClient;
import com.google.android.gms.common.GooglePlayServicesNotAvailableException;
import com.google.android.gms.common.GooglePlayServicesRepairableException;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
final class ba extends AsyncTask {
    private /* synthetic */ az a;

    ba(az azVar) {
        this.a = azVar;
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
        this.a.a.f.m(str);
        this.a.a.e.h(this.a.a.f.d(), this.a.a.f.e(), str, AppEventsConstants.EVENT_NAME_COMPLETED_REGISTRATION, AppEventsConstants.EVENT_PARAM_VALUE_NO, ScoinGameSDK.u(this.a.a), ScoinGameSDK.v(this.a.a));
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