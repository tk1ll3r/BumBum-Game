package defpackage;

import android.view.View;
import android.widget.AdapterView;

/* JADX INFO: loaded from: classes.dex */
final class ds implements AdapterView.OnItemSelectedListener {
    private /* synthetic */ dr a;

    ds(dr drVar) {
        this.a = drVar;
    }

    @Override // android.widget.AdapterView.OnItemSelectedListener
    public final void onItemSelected(AdapterView adapterView, View view, int i, long j) {
        try {
            ns item = this.a.r.getItem(i);
            if (item.a != -1) {
                dr.a(this.a, item);
            }
        } catch (Exception e) {
        }
    }

    @Override // android.widget.AdapterView.OnItemSelectedListener
    public final void onNothingSelected(AdapterView adapterView) {
    }
}