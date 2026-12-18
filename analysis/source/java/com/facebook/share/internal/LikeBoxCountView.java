package com.facebook.share.internal;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.widget.FrameLayout;
import android.widget.TextView;
import com.facebook.R;

/* JADX INFO: loaded from: classes.dex */
public class LikeBoxCountView extends FrameLayout {
    private static /* synthetic */ int[] $SWITCH_TABLE$com$facebook$share$internal$LikeBoxCountView$LikeBoxCountViewCaretPosition;
    private int additionalTextPadding;
    private Paint borderPaint;
    private float borderRadius;
    private float caretHeight;
    private LikeBoxCountViewCaretPosition caretPosition;
    private float caretWidth;
    private TextView likeCountLabel;
    private int textPadding;

    public enum LikeBoxCountViewCaretPosition {
        LEFT,
        TOP,
        RIGHT,
        BOTTOM;

        /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
        public static LikeBoxCountViewCaretPosition[] valuesCustom() {
            LikeBoxCountViewCaretPosition[] likeBoxCountViewCaretPositionArrValuesCustom = values();
            int length = likeBoxCountViewCaretPositionArrValuesCustom.length;
            LikeBoxCountViewCaretPosition[] likeBoxCountViewCaretPositionArr = new LikeBoxCountViewCaretPosition[length];
            System.arraycopy(likeBoxCountViewCaretPositionArrValuesCustom, 0, likeBoxCountViewCaretPositionArr, 0, length);
            return likeBoxCountViewCaretPositionArr;
        }
    }

    static /* synthetic */ int[] $SWITCH_TABLE$com$facebook$share$internal$LikeBoxCountView$LikeBoxCountViewCaretPosition() {
        int[] iArr = $SWITCH_TABLE$com$facebook$share$internal$LikeBoxCountView$LikeBoxCountViewCaretPosition;
        if (iArr == null) {
            iArr = new int[LikeBoxCountViewCaretPosition.valuesCustom().length];
            try {
                iArr[LikeBoxCountViewCaretPosition.BOTTOM.ordinal()] = 4;
            } catch (NoSuchFieldError e) {
            }
            try {
                iArr[LikeBoxCountViewCaretPosition.LEFT.ordinal()] = 1;
            } catch (NoSuchFieldError e2) {
            }
            try {
                iArr[LikeBoxCountViewCaretPosition.RIGHT.ordinal()] = 3;
            } catch (NoSuchFieldError e3) {
            }
            try {
                iArr[LikeBoxCountViewCaretPosition.TOP.ordinal()] = 2;
            } catch (NoSuchFieldError e4) {
            }
            $SWITCH_TABLE$com$facebook$share$internal$LikeBoxCountView$LikeBoxCountViewCaretPosition = iArr;
        }
        return iArr;
    }

    public LikeBoxCountView(Context context) {
        super(context);
        this.caretPosition = LikeBoxCountViewCaretPosition.LEFT;
        initialize(context);
    }

    public void setText(String text) {
        this.likeCountLabel.setText(text);
    }

    public void setCaretPosition(LikeBoxCountViewCaretPosition caretPosition) {
        this.caretPosition = caretPosition;
        switch ($SWITCH_TABLE$com$facebook$share$internal$LikeBoxCountView$LikeBoxCountViewCaretPosition()[caretPosition.ordinal()]) {
            case 1:
                setAdditionalTextPadding(this.additionalTextPadding, 0, 0, 0);
                break;
            case 2:
                setAdditionalTextPadding(0, this.additionalTextPadding, 0, 0);
                break;
            case 3:
                setAdditionalTextPadding(0, 0, this.additionalTextPadding, 0);
                break;
            case 4:
                setAdditionalTextPadding(0, 0, 0, this.additionalTextPadding);
                break;
        }
    }

    @Override // android.view.View
    protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
        int top = getPaddingTop();
        int left = getPaddingLeft();
        int right = getWidth() - getPaddingRight();
        int bottom = getHeight() - getPaddingBottom();
        switch ($SWITCH_TABLE$com$facebook$share$internal$LikeBoxCountView$LikeBoxCountViewCaretPosition()[this.caretPosition.ordinal()]) {
            case 1:
                left = (int) (left + this.caretHeight);
                break;
            case 2:
                top = (int) (top + this.caretHeight);
                break;
            case 3:
                right = (int) (right - this.caretHeight);
                break;
            case 4:
                bottom = (int) (bottom - this.caretHeight);
                break;
        }
        drawBorder(canvas, left, top, right, bottom);
    }

    private void initialize(Context context) {
        setWillNotDraw(false);
        this.caretHeight = getResources().getDimension(R.dimen.com_facebook_likeboxcountview_caret_height);
        this.caretWidth = getResources().getDimension(R.dimen.com_facebook_likeboxcountview_caret_width);
        this.borderRadius = getResources().getDimension(R.dimen.com_facebook_likeboxcountview_border_radius);
        this.borderPaint = new Paint();
        this.borderPaint.setColor(getResources().getColor(R.color.com_facebook_likeboxcountview_border_color));
        this.borderPaint.setStrokeWidth(getResources().getDimension(R.dimen.com_facebook_likeboxcountview_border_width));
        this.borderPaint.setStyle(Paint.Style.STROKE);
        initializeLikeCountLabel(context);
        addView(this.likeCountLabel);
        setCaretPosition(this.caretPosition);
    }

    private void initializeLikeCountLabel(Context context) {
        this.likeCountLabel = new TextView(context);
        FrameLayout.LayoutParams likeCountLabelLayoutParams = new FrameLayout.LayoutParams(-1, -1);
        this.likeCountLabel.setLayoutParams(likeCountLabelLayoutParams);
        this.likeCountLabel.setGravity(17);
        this.likeCountLabel.setTextSize(0, getResources().getDimension(R.dimen.com_facebook_likeboxcountview_text_size));
        this.likeCountLabel.setTextColor(getResources().getColor(R.color.com_facebook_likeboxcountview_text_color));
        this.textPadding = getResources().getDimensionPixelSize(R.dimen.com_facebook_likeboxcountview_text_padding);
        this.additionalTextPadding = getResources().getDimensionPixelSize(R.dimen.com_facebook_likeboxcountview_caret_height);
    }

    private void setAdditionalTextPadding(int left, int top, int right, int bottom) {
        this.likeCountLabel.setPadding(this.textPadding + left, this.textPadding + top, this.textPadding + right, this.textPadding + bottom);
    }

    private void drawBorder(Canvas canvas, float left, float top, float right, float bottom) {
        Path borderPath = new Path();
        float ovalSize = 2.0f * this.borderRadius;
        borderPath.addArc(new RectF(left, top, left + ovalSize, top + ovalSize), -180.0f, 90.0f);
        if (this.caretPosition == LikeBoxCountViewCaretPosition.TOP) {
            borderPath.lineTo((((right - left) - this.caretWidth) / 2.0f) + left, top);
            borderPath.lineTo(((right - left) / 2.0f) + left, top - this.caretHeight);
            borderPath.lineTo((((right - left) + this.caretWidth) / 2.0f) + left, top);
        }
        borderPath.lineTo(right - this.borderRadius, top);
        borderPath.addArc(new RectF(right - ovalSize, top, right, top + ovalSize), -90.0f, 90.0f);
        if (this.caretPosition == LikeBoxCountViewCaretPosition.RIGHT) {
            borderPath.lineTo(right, (((bottom - top) - this.caretWidth) / 2.0f) + top);
            borderPath.lineTo(this.caretHeight + right, ((bottom - top) / 2.0f) + top);
            borderPath.lineTo(right, (((bottom - top) + this.caretWidth) / 2.0f) + top);
        }
        borderPath.lineTo(right, bottom - this.borderRadius);
        borderPath.addArc(new RectF(right - ovalSize, bottom - ovalSize, right, bottom), 0.0f, 90.0f);
        if (this.caretPosition == LikeBoxCountViewCaretPosition.BOTTOM) {
            borderPath.lineTo((((right - left) + this.caretWidth) / 2.0f) + left, bottom);
            borderPath.lineTo(((right - left) / 2.0f) + left, this.caretHeight + bottom);
            borderPath.lineTo((((right - left) - this.caretWidth) / 2.0f) + left, bottom);
        }
        borderPath.lineTo(this.borderRadius + left, bottom);
        borderPath.addArc(new RectF(left, bottom - ovalSize, left + ovalSize, bottom), 90.0f, 90.0f);
        if (this.caretPosition == LikeBoxCountViewCaretPosition.LEFT) {
            borderPath.lineTo(left, (((bottom - top) + this.caretWidth) / 2.0f) + top);
            borderPath.lineTo(left - this.caretHeight, ((bottom - top) / 2.0f) + top);
            borderPath.lineTo(left, (((bottom - top) - this.caretWidth) / 2.0f) + top);
        }
        borderPath.lineTo(left, this.borderRadius + top);
        canvas.drawPath(borderPath, this.borderPaint);
    }
}