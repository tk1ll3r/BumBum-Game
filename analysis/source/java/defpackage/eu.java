package defpackage;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ListAdapter;
import android.widget.ListView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class eu extends dq {
    private ScoinTextView i;
    private ListView j;
    private List k;
    private h l;

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_device_history, viewGroup, false);
        this.j = (ListView) this.a.findViewById(R.id.lv_device);
        if (this.l != null) {
            this.j.setAdapter((ListAdapter) this.l);
        }
        this.i = (ScoinTextView) this.a.findViewById(R.id.txt_empty);
        this.i.setText("Chưa có thiết bị nào");
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("DEVICE_HISTORY");
    }

    @Override // defpackage.dq
    protected final void b() {
        a("", true);
        this.e.e(this.h, this.c.k(), new ev(this), new ew(this));
    }
}