package defpackage;

import android.R;
import android.app.Activity;
import android.app.ProgressDialog;
import android.content.Context;
import android.os.AsyncTask;
import android.view.ContextThemeWrapper;
import java.io.BufferedInputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.net.URL;
import java.net.URLConnection;

/* JADX INFO: loaded from: classes.dex */
public final class ak extends AsyncTask {
    ab a;
    private Context b;
    private ProgressDialog c;
    private String d = "";

    @Override // android.os.AsyncTask
    protected final /* synthetic */ void onPostExecute(Object obj) {
        Integer num = (Integer) obj;
        super.onPostExecute(num);
        if (num.intValue() == -1) {
            this.a.onDownloadError();
        } else {
            this.a.onDownloadComplete(this.d);
        }
        try {
            if (this.c == null || ((Activity) this.b).isFinishing() || !this.c.isShowing()) {
                return;
            }
            this.c.dismiss();
        } catch (Exception e) {
        }
    }

    @Override // android.os.AsyncTask
    protected final /* synthetic */ void onProgressUpdate(Object... objArr) {
        Integer[] numArr = (Integer[]) objArr;
        super.onProgressUpdate(numArr);
        this.c.setProgress(numArr[0].intValue());
    }

    public ak(Context context) {
        this.b = context;
    }

    /* JADX INFO: Access modifiers changed from: private */
    @Override // android.os.AsyncTask
    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
    public Integer doInBackground(String... strArr) {
        File file = new File(ov.e);
        if (!file.exists()) {
            file.mkdirs();
        }
        this.d = file + File.separator + pp.b(strArr[0]);
        try {
            URL url = new URL(strArr[0]);
            URLConnection uRLConnectionOpenConnection = url.openConnection();
            uRLConnectionOpenConnection.connect();
            int contentLength = uRLConnectionOpenConnection.getContentLength();
            BufferedInputStream bufferedInputStream = new BufferedInputStream(url.openStream());
            FileOutputStream fileOutputStream = new FileOutputStream(this.d);
            byte[] bArr = new byte[1024];
            long j = 0;
            while (true) {
                int i = bufferedInputStream.read(bArr);
                if (i != -1) {
                    j += (long) i;
                    publishProgress(Integer.valueOf((int) ((100 * j) / ((long) contentLength))));
                    fileOutputStream.write(bArr, 0, i);
                } else {
                    fileOutputStream.flush();
                    fileOutputStream.close();
                    bufferedInputStream.close();
                    return 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            return -1;
        }
    }

    @Override // android.os.AsyncTask
    protected final void onPreExecute() {
        super.onPreExecute();
        this.c = new ProgressDialog(new ContextThemeWrapper(this.b, R.style.Theme.Holo.Light));
        this.c.setMessage(this.b.getResources().getString(com.vtcmobile.gamesdk.R.string.downloading_update));
        this.c.setCancelable(false);
        this.c.setIndeterminate(false);
        this.c.setMax(100);
        this.c.setProgressStyle(1);
        if (!((Activity) this.b).isFinishing()) {
            this.c.show();
        }
    }
}