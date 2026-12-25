#!/bin/bash
# يكمّل دمج workout-flow وهو في وسط التعارضات. شغّليه من مجلد المشروع (فيه fit2.xcodeproj)
set -e
[ -d fit2.xcodeproj ] || { echo "شغّليه من مجلد المشروع"; exit 1; }
git status | grep -q "Unmerged paths" || { echo "ما فيه دمج جاري"; exit 1; }

# 1) .gitignore: نحتفظ بالسطرين
printf '.DS_Store\nxcuserdata/\n' > .gitignore

# 2) ContentView: نأخذ نسخة workout-flow (واجهة التابات)
git checkout --theirs fit2/ContentView.swift

# 3) project.pbxproj: نحتفظ بالـ targets من الطرفين، وإعدادات التوقيع تبقى كما عندك
python3 - <<'PY'
import re
def depth(lines):
    d=0
    for l in lines:
        s=re.sub(r'/\*.*?\*/','',l); s=re.sub(r'"(\\.|[^"\\])*"','""',s)
        d+=s.count('{')+s.count('(')-s.count('}')-s.count(')')
    return d
p='fit2.xcodeproj/project.pbxproj'
L=open(p).read().split('\n'); out=[]; i=0
while i<len(L):
    if not L[i].startswith('<<<<<<< '): out.append(L[i]); i+=1; continue
    o=[];t=[]; i+=1
    while not L[i].startswith('======='): o.append(L[i]); i+=1
    i+=1
    while not L[i].startswith('>>>>>>> '): t.append(L[i]); i+=1
    i+=1
    if re.search(r'DEVELOPMENT_TEAM|PRODUCT_BUNDLE_IDENTIFIER|NEW_SETTING','\n'.join(o+t)):
        out.extend(o); continue
    rem=[]; d=depth(o); j=i
    while d>0: rem.append(L[j]); d+=depth([L[j]]); j+=1
    seen={l for l in o if l.strip().endswith('};') and ' = {' in l}
    out.extend(o); out.extend(rem); out.extend(l for l in t if l not in seen)
open(p,'w').write('\n'.join(out))
PY
grep -q '^<<<<<<<' fit2.xcodeproj/project.pbxproj && { echo "بقي تعارض في pbxproj"; exit 1; }

# 4) إعادة تسمية الـ ContentView حق الـ onboarding
git mv fit2/Views/ContentView.swift fit2/Views/OnboardingFlowView.swift
python3 - <<'PY'
p='fit2/Views/OnboardingFlowView.swift'; s=open(p).read()
s=s.replace("struct ContentView: View {\n    @State private var viewModel = RootViewModel()\n",
"struct OnboardingFlowView: View {\n    @State private var viewModel: RootViewModel\n\n    /// تُستدعى لما يخلّص المستخدم الـ onboarding (أو يتخطّى التجربة)\n    init(onFinish: @escaping () -> Void = {}) {\n        _viewModel = State(initialValue: RootViewModel(onFinish: onFinish))\n    }\n")
a="                            totalSteps: viewModel.totalSteps,\n                            onBack: viewModel.goBack,\n                            onAccessibility: viewModel.showAccessibility\n                        )\n                    )\n                    .toolbar(.hidden, for: .navigationBar)\n                case .accessibility:"
assert a in s
s=s.replace(a,a.replace("                            onBack","                            onStart: viewModel.finish,\n                            onSkip: viewModel.finish,\n                            onBack",1))
s=s.replace("#Preview {\n    ContentView()","#Preview {\n    OnboardingFlowView()")
open(p,'w').write(s)
p='fit2/ViewModels/RootViewModel.swift'; s=open(p).read()
a="    private let watch: WatchHapticSending\n\n    init(watch: WatchHapticSending = WatchHapticSender.shared) {\n        self.watch = watch\n    }"
assert a in s
s=s.replace(a,"    private let watch: WatchHapticSending\n    private let onFinish: () -> Void\n\n    init(\n        watch: WatchHapticSending = WatchHapticSender.shared,\n        onFinish: @escaping () -> Void = {}\n    ) {\n        self.watch = watch\n        self.onFinish = onFinish\n    }")
s=s.replace("    /// الرجوع للشاشة السابقة","    /// نهاية الـ onboarding: ينتقل التطبيق للشاشة الرئيسية\n    func finish() {\n        onFinish()\n    }\n\n    /// الرجوع للشاشة السابقة")
open(p,'w').write(s)
open('fit2/App/MyApp.swift','w').write('''import SwiftUI

@main
struct MyApp: App {
    /// يظهر الـ onboarding أول مرة فقط
    @AppStorage("didFinishOnboarding") private var didFinishOnboarding = false

    var body: some Scene {
        WindowGroup {
            Group {
                if didFinishOnboarding {
                    ContentView()
                } else {
                    OnboardingFlowView { didFinishOnboarding = true }
                }
            }
            .appEnvironment()
        }
    }
}
''')
PY

# 5) .DS_Store ما لازم يكون في الريبو
git rm -q --cached .DS_Store 2>/dev/null || true
git add -A
echo "تم. الحين افتحي Xcode واعملي Build (⌘B)، وإذا نجح: git commit"
