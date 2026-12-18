package defpackage;

import android.app.Activity;
import android.content.Context;
import android.content.res.Resources;
import android.os.Build;
import android.os.Handler;
import android.os.Message;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.view.accessibility.AccessibilityEvent;
import android.view.accessibility.AccessibilityManager;
import com.facebook.share.internal.ShareConstants;
import java.util.Queue;
import java.util.concurrent.LinkedBlockingQueue;

/* JADX INFO: loaded from: classes.dex */
public final class qx extends Handler {
    private static qx b;
    public final Queue a = new LinkedBlockingQueue();

    private qx() {
    }

    public static synchronized qx a() {
        if (b == null) {
            b = new qx();
        }
        return b;
    }

    public void b() {
        if (!this.a.isEmpty()) {
            qn qnVar = (qn) this.a.peek();
            if (qnVar.a == null) {
                this.a.poll();
            }
            if (qnVar.c()) {
                a(qnVar, 794631, ((long) qnVar.d().b) + qnVar.a().getDuration() + qnVar.b().getDuration());
                return;
            }
            Message messageObtainMessage = obtainMessage(-1040157475);
            messageObtainMessage.obj = qnVar;
            sendMessage(messageObtainMessage);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(qn qnVar, int i, long j) {
        Message messageObtainMessage = obtainMessage(i);
        messageObtainMessage.obj = qnVar;
        sendMessageDelayed(messageObtainMessage, j);
    }

    @Override // android.os.Handler
    public final void handleMessage(Message message) {
        View viewFindViewById;
        qn qnVar = (qn) message.obj;
        if (qnVar == null) {
        }
        switch (message.what) {
            case -1040157475:
                if (!qnVar.c()) {
                    View viewE = qnVar.e();
                    if (viewE.getParent() == null) {
                        ViewGroup.LayoutParams layoutParams = viewE.getLayoutParams();
                        if (layoutParams == null) {
                            layoutParams = new ViewGroup.MarginLayoutParams(-1, -2);
                        }
                        Activity activity = qnVar.a;
                        if (activity != null && !activity.isFinishing()) {
                            ViewGroup.MarginLayoutParams marginLayoutParams = (ViewGroup.MarginLayoutParams) layoutParams;
                            if (Build.VERSION.SDK_INT >= 19 && (activity.getWindow().getAttributes().flags & 67108864) == 67108864 && (viewFindViewById = activity.findViewById(Resources.getSystem().getIdentifier("action_bar_container", ShareConstants.WEB_DIALOG_PARAM_ID, "android"))) != null) {
                                marginLayoutParams.topMargin = viewFindViewById.getBottom();
                            }
                            activity.addContentView(viewE, layoutParams);
                        }
                    }
                    viewE.requestLayout();
                    ViewTreeObserver viewTreeObserver = viewE.getViewTreeObserver();
                    if (viewTreeObserver != null) {
                        viewTreeObserver.addOnGlobalLayoutListener(new qy(this, viewE, qnVar));
                    }
                }
                break;
            case -1040155167:
                View viewE2 = qnVar.e();
                ViewGroup viewGroup = (ViewGroup) viewE2.getParent();
                if (viewGroup != null) {
                    viewE2.startAnimation(qnVar.b());
                    qn qnVar2 = (qn) this.a.poll();
                    viewGroup.removeView(viewE2);
                    if (qnVar2 != null) {
                        qnVar2.a = null;
                        qnVar2.b = null;
                        qnVar2.c = null;
                    }
                    a(qnVar, 794631, qnVar.b().getDuration());
                }
                break;
            case 794631:
                b();
                break;
            default:
                super.handleMessage(message);
                break;
        }
    }

    public static void a(Context context, CharSequence charSequence) {
        AccessibilityManager accessibilityManager;
        int i;
        if (Build.VERSION.SDK_INT >= 4) {
            if (context == null) {
                accessibilityManager = null;
            } else {
                accessibilityManager = (AccessibilityManager) context.getSystemService("accessibility");
            }
            if (accessibilityManager != null && accessibilityManager.isEnabled()) {
                if (Build.VERSION.SDK_INT < 16) {
                    i = 8;
                } else {
                    i = 16384;
                }
                AccessibilityEvent accessibilityEventObtain = AccessibilityEvent.obtain(i);
                accessibilityEventObtain.getText().add(charSequence);
                accessibilityEventObtain.setClassName(qx.class.getName());
                accessibilityEventObtain.setPackageName(context.getPackageName());
                accessibilityManager.sendAccessibilityEvent(accessibilityEventObtain);
            }
        }
    }

    @Override // android.os.Handler
    public final String toString() {
        return "Manager{croutonQueue=" + this.a + '}';
    }
}