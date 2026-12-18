package defpackage;

import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class dw implements qq {
    private /* synthetic */ dr a;

    dw(dr drVar) {
        this.a = drVar;
    }

    @Override // defpackage.qq
    public final void a() {
        if (this.a.s.getVisibility() == 0) {
            this.a.k.setCompoundDrawablesWithIntrinsicBounds(R.drawable.ic_info, 0, R.drawable.ic_arrow_open_blue, 0);
        } else if (this.a.s.getVisibility() == 8) {
            this.a.k.setCompoundDrawablesWithIntrinsicBounds(R.drawable.ic_info, 0, R.drawable.ic_arrow_close_blue, 0);
        }
    }
}