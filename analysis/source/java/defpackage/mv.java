package defpackage;

import android.app.Activity;
import android.app.ProgressDialog;
import android.os.AsyncTask;
import android.view.LayoutInflater;
import android.view.ViewGroup;
import android.widget.TextView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.callback.TransactionStatusCallback;
import com.vtcmobile.gamesdk.models.ScoinTransResult;

/* JADX INFO: loaded from: classes.dex */
public final class mv extends AsyncTask {
    private ProgressDialog a;
    private /* synthetic */ mu b;
    private final /* synthetic */ long c;
    private final /* synthetic */ TransactionStatusCallback d;

    public mv(mu muVar, long j, TransactionStatusCallback transactionStatusCallback) {
        this.b = muVar;
        this.c = j;
        this.d = transactionStatusCallback;
    }

    @Override // android.os.AsyncTask
    protected final /* synthetic */ Object doInBackground(Object... objArr) {
        String[] strArr = (String[]) objArr;
        return pp.f(this.b.g) ? this.b.a(this.c, strArr[0], strArr[1]) : this.b.a(this.c, strArr[0], strArr[1]);
    }

    @Override // android.os.AsyncTask
    protected final /* synthetic */ void onPostExecute(Object obj) {
        ScoinTransResult scoinTransResult = (ScoinTransResult) obj;
        super.onPostExecute(scoinTransResult);
        if (!((Activity) this.b.g).isFinishing() && this.a != null && this.a.isShowing()) {
            this.a.dismiss();
        }
        if (this.d != null) {
            if (scoinTransResult.errorCode == 0 || scoinTransResult.errorCode == -13 || scoinTransResult.errorCode == -12) {
                this.d.onTransactionSuccess(scoinTransResult);
            } else {
                this.d.onTransactionError(scoinTransResult.message);
            }
        }
    }

    @Override // android.os.AsyncTask
    protected final void onPreExecute() {
        super.onPreExecute();
        if (!((Activity) this.b.g).isFinishing()) {
            this.a = new ProgressDialog(this.b.g);
            this.a.show();
        }
        LayoutInflater layoutInflater = (LayoutInflater) this.b.g.getSystemService("layout_inflater");
        this.b.f = layoutInflater.inflate(R.layout.progress_dialog_with_bg, (ViewGroup) null);
        ((TextView) this.b.f.findViewById(R.id.progress_dialog_msg)).setText(this.b.g.getString(R.string.waiting_payment_result));
        this.a.setCancelable(false);
        this.a.setContentView(this.b.f);
    }
}