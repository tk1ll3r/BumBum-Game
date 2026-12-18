package defpackage;

import android.content.Context;
import com.vtcmobile.gamesdk.R;
import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes.dex */
public final class qa extends pr {
    private Pattern b;

    static {
        int i = R.string.validator_regexp;
    }

    public qa(Context context, int i) {
        super(context, i);
    }

    public final void b(String str) {
        this.b = Pattern.compile(str);
    }

    @Override // defpackage.pr
    public final boolean a(String str) throws pu {
        if (this.b != null) {
            return this.b.matcher(str).matches();
        }
        throw new pu("You can set Regexp Pattern first");
    }
}