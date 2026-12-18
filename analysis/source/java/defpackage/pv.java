package defpackage;

import android.content.Context;
import android.text.TextUtils;
import android.widget.TextView;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
public final class pv extends pq {
    private static final int a = R.string.validator_confirm;
    private TextView b;
    private TextView c;
    private Context d;
    private TextView e;
    private final int f = a;

    public pv(TextView textView, TextView textView2) {
        this.b = textView;
        this.c = textView2;
        this.e = this.c;
        this.d = this.e.getContext();
    }

    @Override // defpackage.pq
    public final boolean a() {
        String string = this.b.getText().toString();
        String string2 = this.c.getText().toString();
        if ((!TextUtils.isEmpty(string)) && string.equals(string2)) {
            this.e.setError(null);
            return true;
        }
        this.e.setError(this.d.getString(this.f));
        return false;
    }
}