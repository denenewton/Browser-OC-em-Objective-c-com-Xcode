//
//  AppDelegate.m
//  Browser-OC
//
//  Created by Daniel dos santos Araújo on 4/12/26.
//

#import "AppDelegate.h"
#import <QuartzCore/QuartzCore.h>

@implementation AppDelegate
@synthesize window;

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
    // 1. Configuração da WebView (Permissões de Microfone/Câmera)
        WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
        // Permite que o site peça acesso ao hardware
        if (@available(macOS 12.0, *)) {
            config.preferences.elementFullscreenEnabled = YES;
        }
    
    // Força o navegador a pedir páginas em Português do Brasil
    config.applicationNameForUserAgent = @"Version/15.0 Safari/605.1.15";
    [[NSUserDefaults standardUserDefaults] registerDefaults:@{@"UserAgent": @"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Safari/605.1.15"}];
    config.preferences.javaScriptEnabled = YES;

    // Define o idioma aceito nas requisições HTTP
    [config.userContentController addUserScript:[[WKUserScript alloc] initWithSource:@"window.navigator.languages = ['pt-BR', 'pt'];" injectionTime:WKUserScriptInjectionTimeAtDocumentStart forMainFrameOnly:YES]];

    
    // 2. Configuração da Janela
        NSRect windowFrame = NSMakeRect(0, 0, 1024, 768);
        self.window = [[NSWindow alloc] initWithContentRect:windowFrame
                                                 styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskFullSizeContentView)
                                                   backing:NSBackingStoreBuffered
                                                     defer:NO];
    
    [self.window setTitle:@"Meu Navegador AI"];
    [self.window setTitleVisibility:NSWindowTitleHidden];
    [self.window setTitlebarAppearsTransparent:YES];
    [self.window setMovableByWindowBackground:YES];
    [self.window center];

    NSView *contentView = [self.window contentView];
    NSRect bounds = [contentView bounds];

    CGFloat toolbarHeight = 56;
    NSView *toolbarBg = [[NSView alloc] initWithFrame:NSMakeRect(0, bounds.size.height - toolbarHeight, bounds.size.width, toolbarHeight)];
    [toolbarBg setWantsLayer:YES];
    [toolbarBg.layer setBackgroundColor:[[NSColor windowBackgroundColor] CGColor]];
    [toolbarBg setAutoresizingMask:NSViewWidthSizable | NSViewMinYMargin];

    self.progressIndicator = [[NSProgressIndicator alloc] initWithFrame:NSMakeRect(0, bounds.size.height - toolbarHeight, bounds.size.width, 2)];
    [self.progressIndicator setStyle:NSProgressIndicatorStyleBar];
    [self.progressIndicator setIndeterminate:NO];
    [self.progressIndicator setDisplayedWhenStopped:NO];
    [self.progressIndicator setAutoresizingMask:NSViewWidthSizable | NSViewMinYMargin];

    self.webView = [[WKWebView alloc] initWithFrame:NSMakeRect(0, 0, bounds.size.width, bounds.size.height - toolbarHeight)];
    [self.webView setAutoresizingMask:NSViewWidthSizable | NSViewHeightSizable];
    [self.webView setNavigationDelegate:self];
    [self.webView addObserver:self forKeyPath:@"estimatedProgress" options:NSKeyValueObservingOptionNew context:nil];

    CGFloat elementHeight = 26;
    CGFloat btnY = (toolbarHeight - elementHeight) / 2;
    
    NSButton *backBtn = [[NSButton alloc] initWithFrame:NSMakeRect(80, btnY, 35, elementHeight)];
    [backBtn setTitle:@"<"];
    [backBtn setBezelStyle:NSBezelStyleRounded];
    [backBtn setTarget:self.webView];
    [backBtn setAction:@selector(goBack)];

    NSButton *forwardBtn = [[NSButton alloc] initWithFrame:NSMakeRect(120, btnY, 35, elementHeight)];
    [forwardBtn setTitle:@">"];
    [forwardBtn setBezelStyle:NSBezelStyleRounded];
    [forwardBtn setTarget:self.webView];
    [forwardBtn setAction:@selector(goForward)];

    self.urlField = [[NSTextField alloc] initWithFrame:NSMakeRect(165, btnY, bounds.size.width - 225, elementHeight)];
    [self.urlField setStringValue:@"https://www.google.com"];
    [self.urlField setDelegate:self];
    [self.urlField setBezelStyle:NSTextFieldRoundedBezel];
    [self.urlField setAutoresizingMask:NSViewWidthSizable];

    NSButton *iaBtn = [[NSButton alloc] initWithFrame:NSMakeRect(bounds.size.width - 50, btnY, 40, elementHeight)];
    [iaBtn setTitle:@"IA"];
    [iaBtn setBezelStyle:NSBezelStyleRounded];
    [iaBtn setTarget:self];
    [iaBtn setAction:@selector(abrirIA:)];
    [iaBtn setAutoresizingMask:NSViewMinXMargin];

    [contentView addSubview:self.webView];
    [contentView addSubview:toolbarBg];
    [contentView addSubview:self.progressIndicator];
    [toolbarBg addSubview:backBtn];
    [toolbarBg addSubview:forwardBtn];
    [toolbarBg addSubview:self.urlField];
    [toolbarBg addSubview:iaBtn];

    [self carregarURL:[self.urlField stringValue]];
    [self.window makeKeyAndOrderFront:nil];
    [self.window makeMainWindow];
    [NSApp activateIgnoringOtherApps:YES];

}

- (void)carregarURL:(NSString *)urlText {
    NSString *finalURL = [urlText stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    if (finalURL.length == 0) return;
    if (![finalURL containsString:@"."] || [finalURL containsString:@" "]) {
        finalURL = [NSString stringWithFormat:@"https://google.com%@", [finalURL stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]]];
    } else if (![finalURL hasPrefix:@"http"]) {
        finalURL = [@"https://" stringByAppendingString:finalURL];
    }
    [self.webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:finalURL]]];
}

- (void)abrirIA:(id)sender {
    [self carregarURL:@"https://gemini.google.com/app"];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {
    if ([keyPath isEqualToString:@"estimatedProgress"]) {
        [self.progressIndicator setDoubleValue:self.webView.estimatedProgress];
        if (self.webView.estimatedProgress >= 1.0) {
            [self.progressIndicator setHidden:YES];
        } else {
            [self.progressIndicator setHidden:NO];
        }
    }
}

// Faz o campo de URL carregar quando você aperta ENTER
- (BOOL)control:(NSControl *)control textView:(NSTextView *)textView doCommandBySelector:(SEL)commandSelector {
    if (commandSelector == @selector(insertNewline:)) {
        [self carregarURL:[self.urlField stringValue]];
        return YES;
    }
    return NO;
}

// PERMISSÃO DE MICROFONE E CÂMERA (macOS 12+)
- (void)webView:(WKWebView *)webView requestMediaCapturePermissionForOrigin:(WKSecurityOrigin *)origin initiatedByFrame:(WKFrameInfo *)frame type:(WKMediaCaptureType)type decisionHandler:(void (^)(WKPermissionDecision))decisionHandler {
    decisionHandler(WKPermissionDecisionGrant);
}

@end
