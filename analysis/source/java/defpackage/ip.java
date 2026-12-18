package defpackage;

import android.os.AsyncTask;
import com.google.android.gms.gcm.GoogleCloudMessaging;
import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
final class ip extends AsyncTask {
    private /* synthetic */ ii a;

    ip(ii iiVar) {
        this.a = iiVar;
    }

    /* JADX INFO: Access modifiers changed from: private */
    @Override // android.os.AsyncTask
    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
    public String doInBackground(String... strArr) {
        try {
            if (this.a.r == null) {
                this.a.r = GoogleCloudMessaging.getInstance(this.a.b);
            }
            this.a.s = this.a.r.register(this.a.t);
            String str = "Device registered, registration ID=" + this.a.s;
            ii iiVar = this.a;
            iiVar.e.f(this.a.s, strArr[0], strArr[1], new iq(iiVar), new ir(iiVar));
            ii.a(this.a, this.a.b, this.a.s);
            return str;
        } catch (IOException e) {
            return "Error :" + e.getMessage();
        }
    }
}