// OnePillBattery - One UI 7 tarzı hap (pill) pil simgesi
// iOS 12 / Rootful / Theos (Logos)

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

// ---------------------------------------------------------------
// Ayarlar (istediğin gibi değiştir)
// ---------------------------------------------------------------
static const CGFloat kPillWidth  = 30.0;   // hap genişliği
static const CGFloat kPillHeight = 14.0;   // hap yüksekliği
static const CGFloat kFontSize   = 9.5;    // yüzde yazısı boyutu
static const int     kLowLevel   = 20;     // bu değerin altı kırmızı

// ---------------------------------------------------------------
// Özel hap görünümü
// ---------------------------------------------------------------
@interface OPBPillView : UIView
@property (nonatomic, strong) CALayer      *fillLayer;
@property (nonatomic, strong) CAShapeLayer *boltLayer;
@property (nonatomic, strong) CAShapeLayer *leafLayer;
@property (nonatomic, strong) UILabel      *label;
@property (nonatomic, assign) CGFloat       level;
@property (nonatomic, assign) BOOL          charging;
@property (nonatomic, assign) BOOL          saver;
- (void)updateWithPercent:(int)percent
                 charging:(BOOL)charging
                    saver:(BOOL)saver
                   baseFg:(UIColor *)baseFg;
@end

@implementation OPBPillView

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.clipsToBounds = YES;
        self.userInteractionEnabled = NO;

        _fillLayer = [CALayer layer];
        [self.layer addSublayer:_fillLayer];

        _boltLayer = [CAShapeLayer layer];
        UIBezierPath *p = [UIBezierPath bezierPath];
        [p moveToPoint:CGPointMake(3.5, 0)];
        [p addLineToPoint:CGPointMake(0, 5.0)];
        [p addLineToPoint:CGPointMake(2.5, 5.0)];
        [p addLineToPoint:CGPointMake(1.8, 9.0)];
        [p addLineToPoint:CGPointMake(5.5, 3.8)];
        [p addLineToPoint:CGPointMake(3.0, 3.8)];
        [p closePath];
        _boltLayer.path = p.CGPath;
        _boltLayer.hidden = YES;
        [self.layer addSublayer:_boltLayer];

        // Yaprak (düşük güç modu) - 7x8 kutuda
        _leafLayer = [CAShapeLayer layer];
        UIBezierPath *lp = [UIBezierPath bezierPath];
        [lp moveToPoint:CGPointMake(0.5, 7.5)];
        [lp addCurveToPoint:CGPointMake(6.5, 0.5)
              controlPoint1:CGPointMake(0.0, 2.0)
              controlPoint2:CGPointMake(3.0, 0.5)];
        [lp addCurveToPoint:CGPointMake(0.5, 7.5)
              controlPoint1:CGPointMake(7.0, 3.5)
              controlPoint2:CGPointMake(5.0, 7.5)];
        [lp closePath];
        _leafLayer.path = lp.CGPath;
        _leafLayer.hidden = YES;
        [self.layer addSublayer:_leafLayer];

        _label =[[UILabel alloc] init];
        _label.font = [UIFont systemFontOfSize:kFontSize weight:UIFontWeightBold];
        _label.textAlignment = NSTextAlignmentCenter;
        [self addSubview:_label];
    }
    return self;
}

- (void)updateWithPercent:(int)percent
                 charging:(BOOL)charging
                    saver:(BOOL)saver
                   baseFg:(UIColor *)baseFg {

    if (!baseFg) baseFg = [UIColor whiteColor];

    self.level    = MAX(0, MIN(100, percent)) / 100.0;
    self.charging = charging;
    self.saver    = (saver && !charging);

    UIColor *fill;
    UIColor *textColor;

    if (charging) {
        fill = [UIColor colorWithRed:0.20 green:0.78 blue:0.35 alpha:1.0]; // yeşil
        textColor = [UIColor whiteColor];
    } else if (saver) {
        fill = [UIColor colorWithRed:1.00 green:0.80 blue:0.00 alpha:1.0]; // sarı
        textColor = [UIColor blackColor];
    } else if (percent <= kLowLevel) {
        fill = [UIColor colorWithRed:1.00 green:0.27 blue:0.23 alpha:1.0]; // kırmızı
        textColor = [UIColor whiteColor];
    } else {
        fill = baseFg;
        // Dolgunun tersi renk -> hem dolu hem boş kısımda okunur
        CGFloat r = 1, g = 1, b = 1, a = 1;
        [baseFg getRed:&r green:&g blue:&b alpha:&a];
        CGFloat lum = 0.299 * r + 0.587 * g + 0.114 * b;
        textColor = lum > 0.5 ? [UIColor colorWithWhite:0.15 alpha:1.0]
                              : [UIColor colorWithWhite:0.95 alpha:1.0];
    }

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    self.backgroundColor = [baseFg colorWithAlphaComponent:0.45];   // boş kısım (track)
    self.fillLayer.backgroundColor = fill.CGColor;
    self.boltLayer.fillColor = [UIColor whiteColor].CGColor;
    self.boltLayer.hidden = !charging;
    self.leafLayer.fillColor = [UIColor blackColor].CGColor;
    self.leafLayer.hidden = !self.saver;
    self.label.textColor = textColor;
    self.label.text = [NSString stringWithFormat:@"%d", percent];
    [CATransaction commit];

    [self setNeedsLayout];
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;

    [CATransaction begin];
    [CATransaction setDisableActions:YES];

    self.layer.cornerRadius = h / 2.0;
    self.fillLayer.frame = CGRectMake(0, 0, w * self.level, h);

    [self.label sizeToFit];
    BOOL hasIcon  = (self.charging || self.saver);
    CGFloat iconW = self.charging ? 5.5 : (self.saver ? 7.0 : 0);
    CGFloat gap   = hasIcon ? 1.5 : 0;
    CGFloat total = iconW + gap + self.label.bounds.size.width;
    CGFloat x = (w - total) / 2.0;

    self.boltLayer.frame = CGRectMake(x, (h - 9.0) / 2.0, 5.5, 9.0);
    self.leafLayer.frame = CGRectMake(x, (h - 8.0) / 2.0, 7.0, 8.0);
    self.label.frame = CGRectMake(x + iconW + gap,
                                  (h - self.label.bounds.size.height) / 2.0,
                                  self.label.bounds.size.width,
                                  self.label.bounds.size.height);
    [CATransaction commit];
}

@end

// ---------------------------------------------------------------
// _UIBatteryView hook
// ---------------------------------------------------------------
@interface _UIBatteryView : UIView
@property (nonatomic) double chargePercent;
@property (nonatomic) long long chargingState;
@property (nonatomic) BOOL saverModeActive;
- (void)opb_refresh;
@end

static const void *kOPBPillKey = &kOPBPillKey;

%hook _UIBatteryView

- (void)layoutSubviews {
    %orig;
    [self opb_refresh];
}

- (void)setChargePercent:(double)percent {
    %orig;
    [self opb_refresh];
}

- (void)setChargingState:(long long)state {
    %orig;
    [self opb_refresh];
}

- (void)setSaverModeActive:(BOOL)active {
    %orig;
    [self opb_refresh];
}

%new
- (void)opb_refresh {
    OPBPillView *pill = objc_getAssociatedObject(self, kOPBPillKey);
    if (!pill) {
        pill = [[OPBPillView alloc] initWithFrame:CGRectMake(0, 0, kPillWidth, kPillHeight)];
        objc_setAssociatedObject(self, kOPBPillKey, pill, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [self addSubview:pill];
    }

    // Orijinal pil çizimini gizle
    for (UIView *v in [self.subviews copy]) {
        if (v != pill) v.hidden = YES;
    }
    for (CALayer *l in [self.layer.sublayers copy]) {
        if (l != pill.layer) l.hidden = YES;
    }
    self.clipsToBounds = NO;

    // Değerler
    double level = self.chargePercent;
    if (level <= 0.0 || level > 1.0) {
        UIDevice *d = [UIDevice currentDevice];
        d.batteryMonitoringEnabled = YES;
        if (d.batteryLevel >= 0) level = d.batteryLevel;
    }
    int percent = (int)lround(MAX(0.0, MIN(1.0, level)) * 100.0);

    BOOL charging = (self.chargingState != 0);
    BOOL saver = self.saverModeActive || [NSProcessInfo processInfo].isLowPowerModeEnabled;

    // Durum çubuğunun ön plan rengi (beyaz/siyah)
    UIColor *baseFg = nil;
    if ([self respondsToSelector:@selector(fillColor)]) {
        baseFg = [self valueForKey:@"fillColor"];
    }

    [pill updateWithPercent:percent charging:charging saver:saver baseFg:baseFg];

    pill.bounds = CGRectMake(0, 0, kPillWidth, kPillHeight);
    pill.center = CGPointMake(CGRectGetMidX(self.bounds), CGRectGetMidY(self.bounds));
    [self bringSubviewToFront:pill];
}

%end
