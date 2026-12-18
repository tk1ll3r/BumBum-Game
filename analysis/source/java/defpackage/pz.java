package defpackage;

import android.content.Context;
import android.util.Patterns;
import com.vtcmobile.gamesdk.R;
import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes.dex */
public final class pz extends pr {
    private static final Pattern b = Patterns.PHONE;
    private static final int c = R.string.validator_phone;

    public pz(Context context) {
        super(context, c);
    }

    @Override // defpackage.pr
    public final boolean a(String str) {
        return b.matcher(str).matches();
    }
}