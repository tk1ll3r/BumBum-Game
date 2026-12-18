package defpackage;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class z extends BaseAdapter {
    private LayoutInflater a;
    private Context b;
    private List c;

    public z(Context context, List list) {
        this.b = context;
        this.c = list;
        this.a = (LayoutInflater) this.b.getSystemService("layout_inflater");
    }

    @Override // android.widget.Adapter
    public final View getView(int i, View view, ViewGroup viewGroup) {
        aa aaVar;
        if (view == null) {
            view = this.a.inflate(R.layout.list_transaction_item, viewGroup, false);
            aaVar = new aa((byte) 0);
            aaVar.a = (ScoinTextView) view.findViewById(R.id.txt_sv_name);
            aaVar.b = (ScoinTextView) view.findViewById(R.id.txt_trans_time);
            aaVar.c = (ScoinTextView) view.findViewById(R.id.txt_trans_amount);
            view.setTag(aaVar);
        } else {
            aaVar = (aa) view.getTag();
        }
        og ogVar = (og) getItem(i);
        aaVar.a.setText(ogVar.b);
        aaVar.b.setText(pp.c(ogVar.a));
        aaVar.c.setText(pp.b(ogVar.c));
        return view;
    }

    @Override // android.widget.Adapter
    public final int getCount() {
        return this.c.size();
    }

    @Override // android.widget.Adapter
    public final Object getItem(int i) {
        return this.c.get(i);
    }

    @Override // android.widget.Adapter
    public final long getItemId(int i) {
        return i;
    }
}