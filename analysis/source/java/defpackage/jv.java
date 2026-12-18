package defpackage;

import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.callback.TransactionStatusCallback;
import com.vtcmobile.gamesdk.models.ScoinTransResult;

/* JADX INFO: loaded from: classes.dex */
final class jv implements TransactionStatusCallback {
    private /* synthetic */ js a;

    jv(js jsVar) {
        this.a = jsVar;
    }

    @Override // com.vtcmobile.gamesdk.callback.TransactionStatusCallback
    public final void onTransactionError(String str) {
        d.a(this.a.b, this.a.b.getString(R.string.maintain_error_message));
        ms.a("PAYMENT_CHECKSMS_STATUS", "ERROR", str);
    }

    @Override // com.vtcmobile.gamesdk.callback.TransactionStatusCallback
    public final void onTransactionSuccess(ScoinTransResult scoinTransResult) {
        ms.a("PAYMENT_CHECKSMS_STATUS", "SUCCESS", "ERROR_CODE: " + scoinTransResult.errorCode + " MESSAGE: " + scoinTransResult.message);
        if (scoinTransResult.errorCode == -3) {
            d.b(this.a.b, this.a.r.getString(R.string.error), scoinTransResult.message, new jw(this));
        } else if (scoinTransResult.errorCode == 0) {
            d.b(this.a.b, this.a.r.getString(R.string.congrats), String.format(this.a.r.getString(R.string.pay_success), String.valueOf(scoinTransResult.amount), Long.valueOf(scoinTransResult.transId)), new jx(this, scoinTransResult));
        }
        if (scoinTransResult.errorCode == -12) {
            d.b(this.a.b, this.a.r.getString(R.string.notice), this.a.r.getString(R.string.sms_payment_error_4), new jy(this, scoinTransResult));
        }
    }
}