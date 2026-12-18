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
public final class h extends BaseAdapter {
    private LayoutInflater a;
    private Context b;
    private List c;

    public h(Context context, List list) {
        this.b = context;
        this.c = list;
        this.a = (LayoutInflater) this.b.getSystemService("layout_inflater");
    }

    @Override // android.widget.Adapter
    public final View getView(int i, View view, ViewGroup viewGroup) {
        i iVar;
        byte b = 0;
        if (view == null) {
            view = this.a.inflate(R.layout.list_device_item, viewGroup, false);
            iVar = new i(b);
            iVar.a = (ScoinTextView) view.findViewById(R.id.txt_device_name);
            iVar.b = (ScoinTextView) view.findViewById(R.id.txt_login_time);
            view.setTag(iVar);
        } else {
            iVar = (i) view.getTag();
        }
        nu nuVar = (nu) getItem(i);
        iVar.a.setText(nuVar.a);
        iVar.b.setText(nuVar.b);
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