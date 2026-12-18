package defpackage;

import android.os.AsyncTask;
import com.google.android.gms.gcm.GoogleCloudMessaging;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
public final class bk extends AsyncTask {
    private /* synthetic */ ScoinGameSDK a;

    public bk(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    /* JADX INFO: Access modifiers changed from: private */
    @Override // android.os.AsyncTask
    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
    public String doInBackground(String... strArr) {
        try {
            if (this.a.l == null) {
                this.a.l = GoogleCloudMessaging.getInstance(this.a.b);
            }
            this.a.m = this.a.l.register(this.a.n);
            String str = "Device registered, registration ID=" + this.a.m;
            this.a.j.b(this.a.k, str);
            ScoinGameSDK scoinGameSDK = this.a;
            scoinGameSDK.e.f(this.a.m, strArr[0], strArr[1], new bl(scoinGameSDK), new bm(scoinGameSDK));
            ScoinGameSDK.a(this.a, this.a.b, this.a.m);
            return str;
        } catch (IOException e) {
            return "Error :" + e.getMessage();
        }
    }
}