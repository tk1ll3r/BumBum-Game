package defpackage;

import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class pt extends pq {
    public TextView a;
    private List b = new ArrayList();

    public pt(TextView textView) {
        this.a = textView;
    }

    public final void a(pr prVar) {
        this.b.add(prVar);
    }

    @Override // defpackage.pq
    public final boolean a() {
        for (pr prVar : this.b) {
            try {
                if (!prVar.a(this.a.getText().toString())) {
                    this.a.setError(prVar.a);
                    return false;
                }
            } catch (pu e) {
                e.printStackTrace();
                this.a.setError(e.getMessage());
                return false;
            }
        }
        this.a.setError(null);
        return true;
    }
}