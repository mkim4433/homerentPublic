<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
        <div class="uoko-nav">
            <div class="container clearfix">
                <div class="uoko-navbar-left">
                    <a href="/main/toIndex" class="site-logo"><img src="/img/logo.png" width="218" height="36"></a>
                    <div class="city-selection">
                        <input type="hidden" value="278" id="curr-city-id"/>
                        <input type="hidden" value="30.679943" id="curr-city-latitude"/>
                        <input type="hidden" value="104.067923" id="curr-city-longitude"/>
                        <a href="javascript:;" data-target="#city-list" class="city-cur1 js-drop-down"></a>
                    </div>
                </div>
                <div class="uoko-navbar">
                    <ul>
                        <li><a href="/main/toIndex">首页</a></li>
                        <li><a href="/rentout/findRentOut">我要租房</a></li>
                        <li><a href="/main/toShowQuestions">租前须知</a></li>
                        <li><a href="/owner/pushRequestOwner">房东委托</a></li>
                        <li><a href="/main/toShowAsFor">关于恋家</a></li>
                        <li>
                            <a href="#">
                                <span>JOIN US</span>
                            </a>
                        </li>
                    </ul>
                </div>
                <div class="uoko-navbar-right login-box">
                    <a href="/main/toShowLogin">登录</a><span>|</span><a href="/main/toShowReg">注册</a>
                </div>
            </div>
        </div>