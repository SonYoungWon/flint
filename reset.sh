

cd ~/development/flutter_old/
git checkout $1

cd ~/projects/External/flint

flutter_old pub cache clean

rm -rf /build
cd ios
rm -rf Pods
rm -rf Podfile.lock

cd ..
flutter_old clean
flutter_old pub get
cd ios
pod install

cd ..

flutter_old run
