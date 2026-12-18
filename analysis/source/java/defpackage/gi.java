package defpackage;

import android.os.AsyncTask;
import com.google.android.gms.gcm.GoogleCloudMessaging;
import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
final class gi extends AsyncTask {
    private /* synthetic */ fy a;

    gi(fy fyVar) {
        this.a = fyVar;
    }

    /* JADX INFO: Access modifiers changed from: private */
    @Override // android.os.AsyncTask
    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
    public String doInBackground(String... strArr) {
        try {
            if (this.a.m == null) {
                this.a.m = GoogleCloudMessaging.getInstance(this.a.b);
            }
            this.a.n = this.a.m.register(this.a.o);
            String str = "Device registered, registration ID=" + this.a.n;
            fy fyVar = this.a;
            fyVar.e.f(this.a.n, strArr[0], strArr[1], new gj(fyVar), new ga(fyVar));
            fy.a(this.a, this.a.b, this.a.n);
            return str;
        } catch (IOException e) {
            return "Error :" + e.getMessage();
        }
    }
}