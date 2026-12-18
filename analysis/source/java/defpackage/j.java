package defpackage;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinCheckedTextView;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class j extends ArrayAdapter {
    private LayoutInflater a;

    public j(Context context, int i, List list) {
        super(context, i, list);
        this.a = (LayoutInflater) context.getSystemService("layout_inflater");
    }

    @Override // android.widget.ArrayAdapter, android.widget.Adapter
    public final View getView(int i, View view, ViewGroup viewGroup) {
        k kVar;
        byte b = 0;
        if (view == null) {
            view = this.a.inflate(R.layout.card_item, viewGroup, false);
            k kVar2 = new k(b);
            kVar2.a = (ScoinTextView) view.findViewById(R.id.txt_card_name);
            view.setTag(kVar2);
            kVar = kVar2;
        } else {
            kVar = (k) view.getTag();
        }
        kVar.a.setText(getItem(i).b);
        return view;
    }

    @Override // android.widget.ArrayAdapter, android.widget.BaseAdapter, android.widget.SpinnerAdapter
    public final View getDropDownView(int i, View view, ViewGroup viewGroup) {
        k kVar;
        byte b = 0;
        if (view == null) {
            view = this.a.inflate(R.layout.simple_spinner_dropdown_item, viewGroup, false);
            k kVar2 = new k(b);
            kVar2.b = (ScoinCheckedTextView) view.findViewById(R.id.txt_card_name);
            view.setTag(kVar2);
            kVar = kVar2;
        } else {
            kVar = (k) view.getTag();
        }
        kVar.b.setText(getItem(i).b);
        return view;
    }

    /* JADX INFO: Access modifiers changed from: private */
    @Override // android.widget.ArrayAdapter, android.widget.Adapter
    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
    public ng getItem(int i) {
        return i == super.getCount() ? (ng) super.getItem(i - 1) : (ng) super.getItem(i);
    }

    @Override // android.widget.ArrayAdapter, android.widget.Adapter
    public final long getItemId(int i) {
        return i == super.getCount() ? super.getItemId(i - 1) : super.getItemId(i);
    }

    @Override // android.widget.ArrayAdapter, android.widget.Adapter
    public final int getCount() {
        int count = super.getCount();
        return count > 0 ? count - 1 : count;
    }
}