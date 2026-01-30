function ssr = ssrObj(beta,y,X)
    e = y - X*beta;
    ssr = e'*e;
end
