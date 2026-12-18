package defpackage;

import android.os.AsyncTask;
import com.google.android.gms.gcm.GoogleCloudMessaging;
import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
final class hn extends AsyncTask {
    private /* synthetic */ hh a;

    hn(hh hhVar) {
        this.a = hhVar;
    }

    /* JADX INFO: Access modifiers changed from: private */
    @Override // android.os.AsyncTask
    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
    public String doInBackground(String... strArr) {
        try {
            if (this.a.y == null) {
                this.a.y = GoogleCloudMessaging.getInstance(this.a.b);
            }
            this.a.z = this.a.y.register(this.a.A);
            String str = "Device registered, registration ID=" + this.a.z;
            hh hhVar = this.a;
            hhVar.e.f(this.a.z, strArr[0], strArr[1], new ho(hhVar), new hp(hhVar));
            hh.a(this.a, this.a.b, this.a.z);
            return str;
        } catch (IOException e) {
            return "Error :" + e.getMessage();
        }
    }
}