# Wakatime Menu Bar for OSX 10.9

This app was made for my Intel macbook air, where I am currently using Clion to code. The issue with it is that since I'm using 
OSX mavericks, it's a pretty old version of OSX, so I need to use Clion 2019. It seems that the modern Wakatime extension for
Jetbrains-IDE doesn't work the best on a version of Clion from 7 years ago, so I can't see how much I work.

I got over this issue in Xcode by adding in the time to the File menu, but that was because I had access (and more so the
just-gained knowhow) to mess around with the access. While the Wakatime ide plugin might be open source, I spent about
6 hours the previous day trying to get Clion 2025 to work with extremely moderate to low success. I was done messing around,
and channeling my inner Tim Apple, I wanted something that "just works". 

I made this, which shows the time spent coding in the menu bar. And as a bonus, when I click it, I get summary information
about the last week. This is 100% just to stroke my ego and to remind me that I spent 13 hours this week coding, rather than
going outside, touching grass, spending time with my family, doing my summer homework/coursework, and you know, having a life.

This was compiled on OSX 10.9 and definitely works on Mavericks. This will not compile for Mountain Lion since it uses
NSURLSession, a 10.9 feature, but this can easily be replaced with NSURLConnection (it's just a single function change).
Whether this will work on newer operating systems should not be an issue, but if there are any bugs, please feel free to
raise an issue or pull request.

Check the release for a demo video by the way!!!
