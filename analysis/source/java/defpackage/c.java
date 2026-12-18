package defpackage;

import android.content.Context;
import android.content.res.Resources;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import com.android.volley.toolbox.NetworkImageView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class c extends BaseAdapter {
    private LayoutInflater a;
    private nw b;
    private Resources c;
    private Context d;
    private List e;

    public c(nw nwVar, Context context, List list) {
        this.b = nwVar;
        this.d = context;
        this.e = list;
        this.a = (LayoutInflater) this.d.getSystemService("layout_inflater");
        this.c = context.getResources();
    }

    @Override // android.widget.Adapter
    public final View getView(int i, View view, ViewGroup viewGroup) {
        d dVar;
        byte b = 0;
        if (view == null) {
            view = this.a.inflate(R.layout.payment_amount_item, viewGroup, false);
            dVar = new d(b);
            dVar.a = (ScoinTextView) view.findViewById(R.id.txt_amount);
            dVar.b = (ScoinTextView) view.findViewById(R.id.txt_virtual_amount);
            dVar.c = (NetworkImageView) view.findViewById(R.id.img_virtual_currency_icon);
            dVar.d = (ScoinTextView) view.findViewById(R.id.txt_ingame_currency);
            view.setTag(dVar);
        } else {
            dVar = (d) view.getTag();
        }
        oa oaVar = (oa) getItem(i);
        if (TextUtils.equals(oaVar.d, "sms")) {
            dVar.a.setText(String.format(this.c.getString(R.string.send_format), pp.a(oaVar.b), oaVar.e));
            dVar.a.setCompoundDrawablesWithIntrinsicBounds(R.drawable.ic_payment_sms, 0, 0, 0);
        } else if (TextUtils.equals(oaVar.d, "scoin")) {
            dVar.a.setText(String.format(String.format(this.c.getString(R.string.send_format), pp.a(oaVar.b), "Scoin"), new Object[0]));
            dVar.a.setCompoundDrawablesWithIntrinsicBounds(R.drawable.ic_payment_scoin, 0, 0, 0);
            dVar.a.setCompoundDrawablePadding(10);
        } else if (TextUtils.equals(oaVar.d, "gp")) {
            dVar.a.setText(String.format(this.c.getString(R.string.ggplay_format), oaVar.a));
            dVar.a.setCompoundDrawablesWithIntrinsicBounds(R.drawable.ic_payment_ggplay, 0, 0, 0);
        }
        if (TextUtils.equals(this.b.a, "STRING")) {
            dVar.d.setVisibility(0);
            dVar.c.setVisibility(8);
            dVar.d.setText(this.b.b);
            dVar.d.setTextColor(this.c.getColor(R.color.game_currency_color));
        } else {
            dVar.d.setVisibility(8);
            dVar.c.setVisibility(0);
            dVar.c.setImageUrl(this.b.b, mx.b());
        }
        dVar.b.setText("+ " + pp.a(Double.valueOf(oaVar.c).doubleValue()));
        return view;
    }

    @Override // android.widget.Adapter
    public final int getCount() {
        return this.e.size();
    }

    @Override // android.widget.Adapter
    public final Object getItem(int i) {
        return this.e.get(i);
    }

    @Override // android.widget.Adapter
    public final long getItemId(int i) {
        return i;
    }
}