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
public final class o extends ArrayAdapter {
    private LayoutInflater a;

    public o(Context context, int i, List list) {
        super(context, i, list);
        this.a = (LayoutInflater) context.getSystemService("layout_inflater");
    }

    @Override // android.widget.ArrayAdapter, android.widget.Adapter
    public final View getView(int i, View view, ViewGroup viewGroup) {
        p pVar;
        byte b = 0;
        if (view == null) {
            view = this.a.inflate(R.layout.card_item, viewGroup, false);
            p pVar2 = new p(b);
            pVar2.a = (ScoinTextView) view.findViewById(R.id.txt_card_name);
            view.setTag(pVar2);
            pVar = pVar2;
        } else {
            pVar = (p) view.getTag();
        }
        pVar.a.setText(getItem(i).a);
        return view;
    }

    @Override // android.widget.ArrayAdapter, android.widget.BaseAdapter, android.widget.SpinnerAdapter
    public final View getDropDownView(int i, View view, ViewGroup viewGroup) {
        p pVar;
        byte b = 0;
        if (view == null) {
            view = this.a.inflate(R.layout.simple_spinner_dropdown_item, viewGroup, false);
            p pVar2 = new p(b);
            pVar2.b = (ScoinCheckedTextView) view.findViewById(R.id.txt_card_name);
            view.setTag(pVar2);
            pVar = pVar2;
        } else {
            pVar = (p) view.getTag();
        }
        pVar.b.setText(getItem(i).a);
        return view;
    }

    /* JADX INFO: Access modifiers changed from: private */
    @Override // android.widget.ArrayAdapter, android.widget.Adapter
    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
    public nq getItem(int i) {
        return i == super.getCount() ? (nq) super.getItem(i - 1) : (nq) super.getItem(i);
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