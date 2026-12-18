package defpackage;

import android.content.Context;
import android.text.Html;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.ImageButton;
import com.android.volley.Response;
import com.android.volley.toolbox.NetworkImageView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class t extends BaseAdapter {
    List a;
    private LayoutInflater b;
    private Context c;
    private mu d;
    private String e;

    public t(Context context, List list, mu muVar, String str) {
        this.c = context;
        this.a = list;
        this.d = muVar;
        this.e = str;
        this.b = (LayoutInflater) this.c.getSystemService("layout_inflater");
    }

    @Override // android.widget.Adapter
    public final View getView(int i, View view, ViewGroup viewGroup) {
        y yVar;
        byte b = 0;
        if (view == null) {
            view = this.b.inflate(R.layout.list_support_item, viewGroup, false);
            yVar = new y(b);
            yVar.a = (ScoinTextView) view.findViewById(R.id.tv_support_title);
            yVar.b = (ScoinTextView) view.findViewById(R.id.tv_support_msg);
            yVar.c = (NetworkImageView) view.findViewById(R.id.support_thumb);
            yVar.d = (ScoinButton) view.findViewById(R.id.btn_status);
            yVar.e = (ImageButton) view.findViewById(R.id.btn_delete);
            view.setTag(yVar);
        } else {
            y yVar2 = (y) view.getTag();
            yVar2.c.setImageUrl(null, mx.b());
            yVar = yVar2;
        }
        om omVar = (om) getItem(i);
        if (omVar != null) {
            yVar.a.setText(omVar.b);
            yVar.b.setText(Html.fromHtml(omVar.d));
            yVar.d.setText(omVar.c);
            yVar.c.setImageUrl(omVar.e, mx.b());
            yVar.e.setOnClickListener(new u(this, omVar));
        }
        return view;
    }

    @Override // android.widget.Adapter
    public final int getCount() {
        return this.a.size();
    }

    @Override // android.widget.Adapter
    public final Object getItem(int i) {
        return this.a.get(i);
    }

    @Override // android.widget.Adapter
    public final long getItemId(int i) {
        return i;
    }

    static /* synthetic */ Response.Listener a(t tVar, om omVar) {
        return new w(tVar, omVar);
    }

    static /* synthetic */ Response.ErrorListener d(t tVar) {
        return new x(tVar);
    }
}